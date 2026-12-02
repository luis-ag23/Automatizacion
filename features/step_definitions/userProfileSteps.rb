require_relative '../support/constants'

When('completo el pago con datos de entrega válidos') do
  @app.open_cart
  @app.start_checkout
  delivery = SauceDemo::VALID_DELIVERY
  @app.fill_checkout(delivery[:first_name], delivery[:last_name], delivery[:postal_code])
  @app.continue_checkout
  @app.finish_checkout
end

Then('el enlace About del menú debería apuntar a la página 404 de Sauce Labs') do
  expect(@app.about_href).to eq(SauceDemo::SAUCE_LABS_ERROR_URL)
end

When('mido el tiempo de inicio de sesión de {string} con la contraseña {string}') do |username, password|
  start_time = Time.now
  @app.submit_login(username, password)
  @login_elapsed = Time.now - start_time
end

Then('la carga del catálogo debería tardar al menos {int} segundos') do |min_seconds|
  expect(@login_elapsed).to be >= min_seconds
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
  @sort_alert_message = @app.select_sort_capturing_alert(option)
end

Then('debería mostrarse la alerta de error de ordenamiento {string}') do |expected_alert|
  expect(@sort_alert_message).to eq(expected_alert)
end

Then('el orden del catálogo debería mantenerse sin cambios con {string} primero') do |first_product|
  expect(@app.product_names.first).to eq(first_product)
end

When('inspecciono el diseño visual y los precios del catálogo') do
  @visual_images = @app.product_image_states
  @visual_anomalies = @app.visual_anomalies
  @visual_catalog_prices = @app.product_catalog_entries.each_with_object({}) do |entry, map|
    map[entry['product']] = entry['price']
  end
end

Then('deberían existir anomalías visuales en el catálogo y en el icono del carrito') do
  backpack_image = @visual_images.find { |item| item['name'] == 'Sauce Labs Backpack' }
  expect(backpack_image['placeholder']).to be(true)
  expect(@visual_anomalies['cart_visual_failure']).to be(true)
  expect(@visual_anomalies['misaligned_titles']).to be > 0
  expect(@visual_anomalies['misaligned_buttons']).to be > 0
end

Then('los precios del catálogo deberían diferir de los precios estándar') do
  expect(@visual_catalog_prices).not_to eq(SauceDemo::STANDARD_CATALOG)
end

When('agrego los productos {string} y {string} al carrito') do |first_product, second_product|
  @app.add_product(first_product)
  @app.add_product(second_product)
end

Then('los precios de los productos en el carrito deberían coincidir con los importes y el subtotal del resumen de pago') do
  cart_prices = @app.cart_item_prices
  expected_subtotal = cart_prices.values.sum { |price| price.delete('$').to_f }

  @app.start_checkout
  delivery = SauceDemo::VALID_DELIVERY
  @app.fill_checkout(delivery[:first_name], delivery[:last_name], delivery[:postal_code])
  @app.continue_checkout

  overview_prices = @app.cart_item_prices
  expect(overview_prices).to eq(cart_prices)
  expect(@app.summary_value('subtotal-label')).to eq(format('$%.2f', expected_subtotal))
end
