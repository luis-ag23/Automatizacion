When('abro el carrito de compras') do
  @app.open_cart
end

When('quito el producto {string} del carrito') do |name|
  @app.remove_product(name)
end

When('elimino todos los productos del carrito') do
  @app.remove_all_cart_items
end

Then('el contador del carrito debería coincidir con la cantidad real de {int} productos:') do |expected_count, table|
  expected_products = table.hashes.map { |row| row['producto'] }
  expect(@app.cart_badge).to eq(expected_count.to_s)
  expect(@app.cart_items).to match_array(expected_products)
  expect(@app.cart_items.size).to eq(expected_count)
end

Then('el carrito debería estar vacío') do
  expect(@app.cart_items).to be_empty
end

Then('el carrito debería contener {int} productos') do |quantity|
  expect(@app.cart_items.size).to eq(quantity)
end

Then('el carrito debería contener {string} y {string}') do |item1, item2|
  expect(@app.cart_items).to match_array([item1, item2])
end

Then('el carrito debería contener exactamente estos productos:') do |table|
  expected = table.hashes.map { |row| row['producto'] }
  expect(@app.cart_items).to match_array(expected)
end

Then('el carrito debería contener el producto {string}') do |product_name|
  expect(@app.cart_items).to include(product_name)
end

Then('debería ver el producto {string} en el carrito') do |product_name|
  expect(@app.cart_items).to include(product_name)
end

When('sigo comprando') do
  @app.continue_shopping
end

Given('tengo un carrito de compras vacío') do
  expect(@app.cart_badge_visible?).to be(false)
end

When('intento iniciar el pago') do
  @app.start_checkout
end

Then('no puedo completar mi compra') do
  expect(@app.finish_button_visible?).to be(false)
end

Then('debería ver la página del carrito') do
  expect(@app.cart_page?).to be(true)
end

Then('cada producto del carrito debería tener cantidad {string}') do |expected_quantity|
  quantities = @app.cart_item_quantities
  expect(quantities).not_to be_empty
  # Se evita el matcher `all` porque Capybara define `all` como selector y lo
  # intercepta dentro de los pasos.
  expect(quantities.uniq).to eq([expected_quantity])
end
