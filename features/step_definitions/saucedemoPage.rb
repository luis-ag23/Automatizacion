require 'fileutils'
require_relative '../support/constants'

class SauceDemoPage
  LOGIN_URL = SauceDemo::LOGIN_URL

  def initialize(session = Capybara.current_session)
    @session = session
  end

  # Trazas opcionales para depurar la cuenta lenta: activar con LOGIN_DEBUG=true.
  def debug_log(message)
    return unless ENV['LOGIN_DEBUG'] == 'true'

    FileUtils.mkdir_p('reports')
    File.open(File.join('reports', 'login_debug.log'), 'a') do |file|
      file.puts("#{Time.now.strftime('%H:%M:%S.%L')} #{message}")
    end
  end

  def clean_state
    @session.visit('about:blank')
    open_login
    @session.execute_script("window.localStorage.removeItem('cart-contents')")
    open_login
  end

  def open_login
    @session.visit(LOGIN_URL)
  end

  def enter_username(username)
    set_field_persistently('[data-test="username"]', username)
  end

  def enter_password(password)
    set_field_persistently('[data-test="password"]', password)
  end

  # Las cuentas lentas de SauceDemo pueden limpiar un campo justo después de
  # escribirlo. Este helper re-escribe el valor hasta que se quede estable en el
  # DOM, evitando enviar credenciales vacías. Siempre busca el elemento de nuevo
  # en cada iteración para no depender de referencias que se vuelvan stale.
  def set_field_persistently(selector, value)
    return if value.to_s.empty?

    started = Time.now
    deadline = started + 5

    loop do
      begin
        field = @session.find(selector)
        field.set(value)
        sleep 0.2
        current = @session.find(selector).value
        if current != value
          # Si send_keys no deja el valor (autofill del gestor de contraseñas),
          # se escribe por DOM disparando los eventos que React escucha.
          set_field_with_events(selector, value)
          sleep 0.1
          current = @session.find(selector).value
        end
        debug_log("set #{selector}: #{current.inspect} tras #{(Time.now - started).round(2)}s")
        return if current == value
      rescue StandardError => e
        debug_log(
          "set #{selector}: #{e.class} " \
          "#{e.message.to_s.lines.first.to_s.strip} tras #{(Time.now - started).round(2)}s"
        )
        return if Time.now > deadline
      end

      break if Time.now > deadline

      sleep 0.1
    end
  end

  # Escribe el valor directamente en el DOM y dispara los eventos que React
  # escucha, de modo que el estado del formulario quede sincronizado.
  def set_field_with_events(selector, value)
    @session.execute_script(<<~JS, selector, value)
      const element = document.querySelector(arguments[0]);
      if (!element) return false;

      const setter = Object.getOwnPropertyDescriptor(
        window.HTMLInputElement.prototype,
        'value'
      ).set;
      setter.call(element, arguments[1]);
      element.dispatchEvent(new Event('input', { bubbles: true }));
      element.dispatchEvent(new Event('change', { bubbles: true }));
      return true;
    JS
  end

  def click_login
    @session.find('[data-test="login-button"]').click
  end

  def click_login_with_js
    @session.execute_script('arguments[0].click()', @session.find('[data-test="login-button"]'))
  end

  def login(username, password)
    enter_username(username)
    enter_password(password)
    click_login
    return if products_page?(wait: 2) || has_error_message?
    return unless login_page?(wait: 0)

    click_login_with_js
  end

  def submit_login(username, password)
    debug_log("submit_login usuario=#{username} pass_len=#{password.to_s.length}")

    6.times do |attempt|
      # Recargar solo si ya no estamos en el formulario. Las cuentas lentas
      # tardan en hidratar React: si se recarga en cada reintento, se vuelve a
      # escribir antes de que los eventos estén activos y el campo se pierde.
      open_login if attempt.positive? && !login_page?(wait: 0)

      # Cerrar el error del intento anterior: si sigue visible, la espera lo
      # confundiría con el resultado del nuevo envío.
      dismiss_error_message if has_error_message?(wait: 0)
      debug_log("intento #{attempt + 1} url=#{@session.current_url}")

      enter_username(username)
      enter_password(password)
      debug_log(
        "antes de clic usuario=#{field_value('[data-test="username"]').inspect} " \
        "pass=#{field_value('[data-test="password"]').inspect}"
      )

      click_login
      if wait_for_login_outcome(60)
        loaded = products_page?(wait: 0)
        current_error = begin
          has_error_message?(wait: 0) ? error_message : nil
        rescue StandardError
          nil
        end
        debug_log("resultado productos=#{loaded} error=#{current_error.inspect}")

        return true if loaded

        # Sin mensaje de error pero el catálogo aún no apareció (cuenta lenta).
        # Esperar explícitamente a que cargue antes de considerar el login exitoso.
        unless current_error
          loaded = wait_for_products(60)
          debug_log("sin error; catalogo tras espera=#{loaded}")
          return true if loaded
        end

        # The slow demo account can lose a field while React re-renders. Retry
        # when the server reports a missing value even though it was typed.
        missing_typed_field = [
          'Epic sadface: Username is required',
          'Epic sadface: Password is required'
        ].include?(current_error) && !username.to_s.empty? && !password.to_s.empty?
        if missing_typed_field
          debug_log('campo perdido; se reintenta sin recargar')
          next
        end

        return true
      end

      debug_log("sin resultado tras 60s url=#{@session.current_url}")
      if login_page?(wait: 0) && !has_error_message?(wait: 0)
        enter_username(username)
        enter_password(password)
        debug_log(
          "fallback js usuario=#{field_value('[data-test="username"]').inspect} " \
          "pass=#{field_value('[data-test="password"]').inspect}"
        )
        click_login_with_js
        return true if wait_for_login_outcome(30)
      end

      # A slow account can leave the browser between screens. Reload and go
      # to the catalog, which is what a shopper would do next.
      return true if recover_catalog(30)
    end

    debug_log('submit_login agotó los intentos sin éxito')
    false
  end

  def field_value(selector)
    @session.find(selector).value
  rescue StandardError
    nil
  end

  def recover_catalog(seconds)
    begin
      @session.refresh
      return true if wait_for_products(seconds)
    rescue StandardError
      # The page can be mid-navigation; fall through to a direct visit.
    end

    visit_path('/inventory.html')
    wait_for_products(seconds)
  end

  def wait_for_products(seconds)
    deadline = Time.now + seconds

    loop do
      return true if products_page?(wait: 0)
      return false if Time.now > deadline

      sleep 0.5
    end
  end

  def wait_for_login_outcome(seconds)
    deadline = Time.now + seconds

    loop do
      return true if products_page?(wait: 0) || has_error_message?(wait: 0)
      return false if Time.now > deadline

      sleep 0.5
    end
  end

  def error_message
    @session.find('[data-test="error"]').text.strip
  end

  def dismiss_error_message
    @session.find('[data-test="error-button"]').click
  end

  def products_page?(wait: Capybara.default_max_wait_time)
    @session.has_css?('[data-test="inventory-list"]', wait: wait) &&
      @session.has_css?('.title', text: 'Products', wait: wait)
  end

  def product_catalog_summary
    heading = if @session.has_css?('.title', wait: 0)
      @session.find('.title', wait: 0).text.strip
    end

    {
      url: current_url,
      heading: heading,
      inventory_visible: @session.has_css?('[data-test="inventory-list"]', wait: 0),
      products: @session.all('[data-test="inventory-item-name"]', wait: 0).map(&:text)
    }
  end

  def product_names
    @session.all('[data-test="inventory-item-name"]').map(&:text)
  end

  def product_prices
    @session.all('[data-test="inventory-item-price"]').map { |price| price.text.delete('$').to_f }
  end

  def product_catalog_entries
    @session.all('[data-test="inventory-item"]').map do |item|
      {
        'product' => item.find('[data-test="inventory-item-name"]').text.strip,
        'price' => item.find('[data-test="inventory-item-price"]').text.strip
      }
    end
  end

  def add_product(name)
    item = @session.find('[data-test="inventory-item"]', text: name)
    return if item.find('button.btn_inventory').text.strip == 'Remove'

    item.find('button.btn_inventory').click
    return if product_added?(name, 3)

    # The slow demo account can ignore a native click while its page is settling.
    @session.execute_script('arguments[0].click()', product_button(name))
    return if product_added?(name, 5)

    raise "The product #{name} could not be added to the cart"
  end

  def product_button(name)
    @session.find('[data-test="inventory-item"]', text: name)
            .find('button.btn_inventory')
  end

  def product_added?(name, wait)
    @session.find('[data-test="inventory-item"]', text: name)
            .has_button?('Remove', wait: wait)
  rescue Capybara::ElementNotFound
    false
  end

  def cart_badge
    @session.find('[data-test="shopping-cart-badge"]').text
  end

  def cart_badge_visible?
    @session.has_css?('[data-test="shopping-cart-badge"]', wait: 1)
  end

  def sort_by(option)
    @session.find('select.product_sort_container').select(option)
  end

  def selected_sort_option
    @session.find('select.product_sort_container').find('option:checked').text.strip
  end

  def select_sort_capturing_alert(option)
    sort_by(option)
    deadline = Time.now + Capybara.default_max_wait_time

    loop do
      alert = @session.driver.browser.switch_to.alert
      text = alert.text
      alert.accept
      return text
    rescue Selenium::WebDriver::Error::NoSuchAlertError
      return nil if Time.now > deadline

      sleep 0.1
    end
  end

  def try_add_product(name)
    @session.find('[data-test="inventory-item"]', text: name)
            .find('button.btn_inventory').click
  end

  def open_product(name)
    item = @session.find('[data-test="inventory-item"]', text: name)
    item.find('[data-test$="-title-link"]').click
  end

  def detail_name
    @session.find('[data-test="inventory-item-name"]').text
  end

  def back_to_products
    @session.find('[data-test="back-to-products"]').click
  end

  def open_menu
    @session.find('#react-burger-menu-btn').click
    return if @session.has_css?(
      '#react-burger-cross-btn',
      visible: true,
      wait: Capybara.default_max_wait_time
    )

    @session.execute_script('arguments[0].click()', @session.find('#react-burger-menu-btn'))
    @session.find('#react-burger-cross-btn', visible: true, wait: Capybara.default_max_wait_time)
  end

  def close_menu
    @session.find('#react-burger-cross-btn').click
    return if @session.has_no_css?('#react-burger-cross-btn', visible: true, wait: 3)

    # Retry with a direct click if the menu is still animating open.
    @session.execute_script('arguments[0].click()', @session.find('#react-burger-cross-btn'))
  end

  def menu_options
    @session.all('.bm-item-list a', visible: true).map { |option| option.text.strip }
  end

  def menu_closed?
    @session.has_no_css?('#react-burger-cross-btn', visible: true, wait: Capybara.default_max_wait_time) &&
      menu_options.empty?
  end

  def click_all_items
    @session.find('#inventory_sidebar_link').click
  end

  def click_about
    @session.find('#about_sidebar_link').click
  end

  def current_url
    @session.current_url
  end

  def logout
    @session.find('#logout_sidebar_link').click
  end

  def reset_app_state
    @session.find('#reset_sidebar_link').click
  end

  def login_page?(wait: Capybara.default_max_wait_time)
    @session.has_css?('[data-test="username"]', wait: wait) &&
      @session.has_css?('[data-test="login-button"]', wait: wait)
  end

  def open_cart
    @session.find('[data-test="shopping-cart-link"]').click
    return if @session.has_css?('.cart_list', wait: 3)

    # The slow demo account can ignore a native click while its page is settling.
    @session.execute_script('arguments[0].click()', @session.find('[data-test="shopping-cart-link"]'))
    @session.find('.cart_list', wait: Capybara.default_max_wait_time)
  end

  def cart_page?(wait: Capybara.default_max_wait_time)
    @session.has_css?('.cart_list', wait: wait) &&
      @session.has_css?('[data-test="continue-shopping"]', wait: wait)
  end

  def cart_items
    @session.find('.cart_list', wait: Capybara.default_max_wait_time)
    @session.all('.cart_item [data-test="inventory-item-name"]').map(&:text)
  end

  def cart_row(name)
    name_literal = xpath_literal(name)
    @session.find(
      :xpath,
      "//*[contains(concat(' ', normalize-space(@class), ' '), ' cart_item ')]" \
      "[.//*[@data-test='inventory-item-name'][normalize-space()=#{name_literal}]]"
    )
  end

  def xpath_literal(text)
    return %("#{text}") if text.include?("'") && !text.include?('"')
    return "'#{text}'" unless text.include?("'")

    parts = text.split("'").map { |part| "'#{part}'" }
    "concat(#{parts.join(%(, "'", ))})"
  end

  def remove_product(name)
    cart_row(name).find('button[data-test^="remove-"]').click
  end

  def remove_all_cart_items
    while @session.has_css?('.cart_item button[data-test^="remove-"]', wait: 1)
      @session.first('.cart_item button[data-test^="remove-"]').click
    end
  end

  def cart_item_prices
    @session.find('.cart_list', wait: Capybara.default_max_wait_time)
    @session.all('.cart_item').each_with_object({}) do |row, prices|
      name = row.find('[data-test="inventory-item-name"]').text.strip
      prices[name] = row.find('[data-test="inventory-item-price"]').text.strip
    end
  end

  def cart_item_quantities
    @session.find('.cart_list', wait: Capybara.default_max_wait_time)
    @session.all('.cart_item').map do |row|
      row.find('[data-test="item-quantity"], .cart_quantity').text.strip
    end
  end

  def continue_shopping
    @session.find('[data-test="continue-shopping"]').click
  end

  def start_checkout
    @session.find('[data-test="checkout"]').click
    return if checkout_information?(wait: 3)

    # The demo can ignore a native click while the page is settling.
    @session.execute_script('arguments[0].click()', @session.find('[data-test="checkout"]'))
    @session.find('[data-test="firstName"]', wait: Capybara.default_max_wait_time)
  end

  def fill_checkout(first_name, last_name, postal_code)
    @session.find('[data-test="firstName"]').set(first_name)
    @session.find('[data-test="lastName"]').set(last_name)
    @session.find('[data-test="postalCode"]').set(postal_code)
  end

  def continue_checkout
    @session.find('[data-test="continue"]').click
  end

  def summary_value(test_id)
    @session.find("[data-test=\"#{test_id}\"]").text.split(':').last.strip
  end

  def finish_checkout
    @session.find('[data-test="finish"]').click
  end

  def payment_information
    @session.find('[data-test="payment-info-value"]').text.strip
  end

  def shipping_information
    @session.find('[data-test="shipping-info-value"]').text.strip
  end

  def confirmation_message
    @session.find('[data-test="complete-header"]').text
  end

  def cancel_checkout
    @session.find('[data-test="cancel"]').click
  end

  def visit_path(path)
    base = LOGIN_URL.chomp('/')
    clean_path = path.start_with?('/') ? path : "/#{path}"
    @session.visit("#{base}#{clean_path}")
  end

  def reload_page
    @session.driver.browser.navigate.refresh
  end

  def go_back
    @session.driver.browser.navigate.back
  end

  def add_to_cart_detail
    @session.find('button[data-test^="add-to-cart"]').click
  end

  def remove_from_detail
    @session.find('button[data-test^="remove"]').click
  end

  def detail_button_text
    @session.find('.inventory_details_desc_container button.btn_inventory').text.strip
  end

  def detail_price
    @session.find('[data-test="inventory-item-price"]').text.strip
  end

  def remove_from_catalog(name)
    item = @session.find('[data-test="inventory-item"]', text: name)
    item.find('button[data-test^="remove-"]').click
  end

  def button_text_for_product(name)
    item = @session.find('[data-test="inventory-item"]', text: name)
    item.find('button.btn_inventory').text.strip
  end

  def all_product_buttons
    @session.all('button.btn_inventory').map(&:text).map(&:strip)
  end

  def product_image_states
    deadline = Time.now + Capybara.default_max_wait_time

    loop do
      states = @session.evaluate_script(<<~JS)
        Array.from(document.querySelectorAll('[data-test="inventory-item"]')).map(function (item) {
          var image = item.querySelector('img');
          return {
            name: item.querySelector('[data-test="inventory-item-name"]').textContent.trim(),
            complete: !!(image && image.complete),
            rendered: !!(image && image.complete && image.naturalWidth > 0),
            placeholder: !!(image && /sl-404/.test(image.getAttribute('src') || ''))
          };
        })
      JS

      return states if states.all? { |state| state['complete'] }
      break if Time.now > deadline

      sleep 0.2
    end

    raise 'The product pictures did not finish loading'
  end

  def back_home
    @session.find('[data-test="back-to-products"]').click
  end

  def has_error_message?(wait: 2)
    @session.has_css?('[data-test="error"]', wait: wait)
  end

  # Espera a que el error desaparezca. No alcanza con has_css?: el mensaje
  # puede seguir en el DOM un instante mientras React cambia de pantalla.
  def wait_for_no_error_message(wait: 5)
    @session.has_no_css?('[data-test="error"]', wait: wait, visible: true)
  end

  def checkout_information?(wait: Capybara.default_max_wait_time)
    @session.has_css?('[data-test="firstName"]', wait: wait) &&
      @session.has_css?('[data-test="continue"]', wait: wait)
  end

  def checkout_overview?
    @session.has_css?('[data-test="subtotal-label"]')
  end

  def finish_button_visible?
    @session.has_css?('[data-test="finish"]', wait: 1)
  end

  def visual_anomalies
    @session.evaluate_script(<<~JS)
      {
        cart_visual_failure: !!document.querySelector('#shopping_cart_container.visual_failure'),
        misaligned_titles: document.querySelectorAll('.inventory_item_name.align_right').length,
        misaligned_buttons: document.querySelectorAll('.btn_inventory_misaligned').length
      }
    JS
  end
end
