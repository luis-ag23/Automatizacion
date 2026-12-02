class SauceDemoPage
  LOGIN_URL = 'https://www.saucedemo.com/'.freeze

  def initialize(session = Capybara.current_session)
    @session = session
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
    @session.find('[data-test="username"]').set(username)
  end

  def enter_password(password)
    @session.find('[data-test="password"]').set(password)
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

  def error_message
    @session.find('[data-test="error"]').text.strip
  end

  def products_page?(wait: Capybara.default_max_wait_time)
    @session.has_css?('[data-test="inventory-list"]', wait: wait) &&
      @session.has_css?('.title', text: 'Products', wait: wait)
  end

  def product_count
    @session.all('[data-test="inventory-item"]').size
  end

  def product_names
    @session.all('[data-test="inventory-item-name"]').map(&:text)
  end

  def product_prices
    @session.all('[data-test="inventory-item-price"]').map { |price| price.text.delete('$').to_f }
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
    @session.find('#react-burger-cross-btn', visible: true, wait: Capybara.default_max_wait_time)
  end

  def close_menu
    @session.find('#react-burger-cross-btn').click
    return if @session.has_no_css?('#react-burger-cross-btn', visible: true, wait: 3)

    # Retry with a direct click if the menu is still animating open.
    @session.execute_script('arguments[0].click()', @session.find('#react-burger-cross-btn'))
  end

  def menu_open?
    @session.has_css?('.bm-menu-wrap', visible: true) &&
      @session.has_css?('#react-burger-cross-btn', visible: true, wait: 2)
  end

  def menu_closed?
    @session.has_no_css?('#react-burger-cross-btn', visible: true, wait: Capybara.default_max_wait_time)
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

  def cart_items
    # Wait until the cart or order summary has rendered before reading it.
    @session.find('.cart_list', wait: Capybara.default_max_wait_time)
    @session.all('.cart_item [data-test="inventory-item-name"]').map(&:text)
  end

  def remove_product(name)
    item = @session.find('.cart_item', text: name)
    item.find('button[data-test^="remove-"]').click
  end

  def continue_shopping
    @session.find('[data-test="continue-shopping"]').click
  end

  def start_checkout
    @session.find('[data-test="checkout"]').click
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

  def product_image_sources
    @session.all('.inventory_item_img img').map { |img| img[:src] }
  end

  def back_home
    @session.find('[data-test="back-to-products"]').click
  end

  def has_error_message?
    @session.has_css?('[data-test="error"]', wait: 2)
  end

  def checkout_information?
    @session.has_css?('[data-test="firstName"]') &&
      @session.has_css?('[data-test="continue"]')
  end

  def checkout_overview?
    @session.has_css?('[data-test="subtotal-label"]')
  end

  def finish_button_visible?
    @session.has_css?('[data-test="finish"]', wait: 1)
  end
end
