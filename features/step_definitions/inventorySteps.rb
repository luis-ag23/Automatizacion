require_relative '../support/constants'

Given('estoy viendo el detalle de {string}') do |name|
  @app.open_product(name)
end

Given('el catálogo está ordenado por {string}') do |option|
  @app.sort_by(option)
  expect(@app.selected_sort_option).to eq(option)
end

When('observo la lista de productos') do
  @catalog_products = @app.product_names
  @catalog_entries = @app.product_catalog_entries
end

Then('debería ver exactamente estos productos en el catálogo:') do |table|
  expected = table.hashes.map { |row| row['producto'] }
  expect(@catalog_products).to match_array(expected)
end

Then('debería ver exactamente estos productos y precios en el catálogo:') do |table|
  actual = @app.product_catalog_entries.map do |entry|
    { 'producto' => entry['product'], 'precio' => entry['price'] }
  end
  expect(actual).to match_array(table.hashes)
end

Given('he agregado los siguientes productos al carrito:') do |table|
  table.hashes.each do |row|
    @app.add_product(row['producto'])
  end
end

Given('he agregado el producto {string} al carrito') do |name|
  @app.add_product(name)
end

When('agrego el producto {string} al carrito') do |name|
  @app.add_product(name)
end

Then('debería ver la cantidad {string} en el icono del carrito de compras') do |quantity|
  expect(@app.cart_badge).to eq(quantity)
end

Then('no debería ver ninguna cantidad de productos en el icono del carrito de compras') do
  expect(@app.cart_badge_visible?).to be(false)
end

When('ordeno los productos por {string}') do |option|
  @app.sort_by(option)
end

Then('los productos deberían estar ordenados por {string}') do |order|
  names = @app.product_names
  prices = @app.product_prices
  expect(names).to match_array(SauceDemo::STANDARD_CATALOG.keys)

  case order
  when 'nombre de A a Z'
    expect(names).to eq(SauceDemo::STANDARD_CATALOG.keys)
  when 'nombre de Z a A'
    expect(names).to eq(SauceDemo::STANDARD_CATALOG.keys.reverse)
  when 'precio de menor a mayor'
    expect(prices).to eq(prices.sort)
  when 'precio de mayor a menor'
    expect(prices).to eq(prices.sort.reverse)
  else
    raise "Orden desconocido: #{order}"
  end
end

Then('la opción de orden seleccionada debería seguir siendo {string}') do |expected_option|
  expect(@app.selected_sort_option).to eq(expected_option)
end

Then('los productos del catálogo deberían estar ordenados por precio de mayor a menor') do
  prices = @app.product_prices
  expect(prices).to eq(prices.sort.reverse)
end

Then('el primer producto visible debería ser {string}') do |first_item|
  expect(@app.product_names.first).to eq(first_item)
end

Then('el último producto visible debería ser {string}') do |last_item|
  expect(@app.product_names.last).to eq(last_item)
end

When('abro el detalle de {string}') do |name|
  @app.open_product(name)
end

Then('debería ver la página de detalle de {string}') do |name|
  expect(@app.detail_name).to eq(name)
  expect(@app.current_url).to include('/inventory-item.html')
  expect(@app.detail_price).to eq(SauceDemo::STANDARD_CATALOG.fetch(name))
  expect(['Add to cart', 'Remove']).to include(@app.detail_button_text)
end

When('agrego el producto desde la página de detalle') do
  @app.add_to_cart_detail
end

When('quito el producto desde la página de detalle') do
  @app.remove_from_detail
end

Then('el botón de la página de detalle debería mostrar {string}') do |expected_text|
  expect(@app.detail_button_text).to eq(expected_text)
end

Then('el precio del producto en la página de detalle debería ser {string}') do |expected_price|
  expect(@app.detail_price).to eq(expected_price)
end

When('vuelvo a la lista de productos') do
  @app.back_to_products
end

Then('el botón de {string} en el catálogo debería mostrar {string}') do |product_name, expected_text|
  expect(@app.button_text_for_product(product_name)).to eq(expected_text)
end

When('quito el producto {string} del catálogo') do |product_name|
  @app.remove_from_catalog(product_name)
end

Then('todos los botones del catálogo de productos deberían mostrar {string}') do |expected_label|
  labels = @app.all_product_buttons
  expect(labels).to eq(Array.new(SauceDemo::STANDARD_CATALOG.size, expected_label))
end
