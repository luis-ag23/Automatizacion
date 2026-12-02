require_relative '../support/constants'

Given('he iniciado sesión como {string} con la contraseña {string}') do |username, password|
  @app.submit_login(username, password)
  expect(@app.products_page?(wait: 45)).to be(true)
end

Given('he intentado iniciar sesión con el usuario {string} y la contraseña {string}') do |username, password|
  @app.submit_login(username, password)
  expect(@app.has_error_message?).to be(true)
  if username == 'locked_out_user'
    expect(@app.error_message).to eq('Epic sadface: Sorry, this user has been locked out.')
  end
end

Given('he intentado abrir la página de productos sin iniciar sesión') do
  @app.visit_path('/inventory.html')
  expect(@app.login_page?).to be(true)
end

When('completo el pago con datos de entrega válidos') do
  @app.open_cart
  @app.start_checkout
  delivery = SauceDemo::VALID_DELIVERY
  @app.fill_checkout(delivery[:first_name], delivery[:last_name], delivery[:postal_code])
  @app.continue_checkout
  @app.finish_checkout
end

When('intento agregar estos productos restringidos al carrito:') do |table|
  @restricted_products = table.hashes.map { |row| row['producto'] }
  @restricted_products.each { |name| @app.try_add_product(name) }
end

Then('esos productos restringidos deberían permanecer sin agregarse con el botón {string}') do |expected_label|
  @restricted_products.each do |name|
    expect(@app.button_text_for_product(name)).to eq(expected_label)
  end
end

When('intento ordenar el catálogo por {string}') do |option|
  @catalog_order_before_sort = @app.product_names
  @sort_alert_message = @app.select_sort_capturing_alert(option)
end

Then('debería mostrarse la alerta de error de ordenamiento {string}') do |expected_alert|
  expect(@sort_alert_message).to eq(expected_alert)
end

Then('el orden del catálogo debería mantenerse sin cambios con {string} primero') do |first_product|
  expect(@app.product_names.first).to eq(first_product)
  expect(@app.product_names).to eq(@catalog_order_before_sort)
end

When('inspecciono el diseño visual del catálogo y del carrito') do
  @visual_images = @app.product_image_states
  @visual_anomalies = @app.visual_anomalies
end

Then('deberían existir anomalías visuales en el catálogo y en el icono del carrito') do
  backpack_image = @visual_images.find { |item| item['name'] == 'Sauce Labs Backpack' }
  expect(backpack_image['rendered']).to be(true)
  expect(@visual_anomalies['cart_visual_failure']).to be(true)
  # SauceDemo marca dos títulos desalineados y un botón fuera de posición.
  expect(@visual_anomalies['misaligned_titles']).to eq(2)
  expect(@visual_anomalies['misaligned_buttons']).to eq(1)
end

Given('he revisado los precios del catálogo') do
  @catalog_prices = @app.product_catalog_entries.each_with_object({}) do |entry, prices|
    prices[entry['product']] = entry['price']
  end
end

Given('he agregado los productos {string} y {string} al carrito') do |first_product, second_product|
  @app.add_product(first_product)
  @app.add_product(second_product)
end

When('abro el resumen del pago') do
  @app.open_cart
  @cart_prices = @app.cart_item_prices
  @app.start_checkout
  delivery = SauceDemo::VALID_DELIVERY
  @app.fill_checkout(delivery[:first_name], delivery[:last_name], delivery[:postal_code])
  @app.continue_checkout
end

Then('los precios del carrito y del resumen deberían coincidir con los precios reales y con el subtotal') do
  # El catálogo del usuario visual muestra precios alterados; el carrito y el
  # resumen conservan los precios reales, por eso se comparan contra el catálogo estándar.
  expect(@catalog_prices).not_to eq(SauceDemo::STANDARD_CATALOG)

  expected_cart_prices = SauceDemo::STANDARD_CATALOG.select do |product, _price|
    @cart_prices.key?(product)
  end
  expect(@cart_prices).to eq(expected_cart_prices)

  overview_prices = @app.cart_item_prices
  expect(overview_prices).to eq(@cart_prices)

  expected_subtotal = @cart_prices.values.sum { |price| price.delete('$').to_f }
  expect(@app.summary_value('subtotal-label')).to eq(format('$%.2f', expected_subtotal))
end
