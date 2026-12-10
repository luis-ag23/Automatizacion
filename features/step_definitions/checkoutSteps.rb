require_relative '../support/constants'

Given('tengo el producto {string} en el carrito') do |name|
  @app.add_product(name)
end

Given('tengo estos productos en el carrito:') do |table|
  table.hashes.each do |row|
    @app.add_product(row['producto'])
  end
end

Given('estoy en la página de información de pago') do
  @app.open_cart
  @app.start_checkout
  expect(@app.checkout_information?).to be(true)
end

Given('estoy en el resumen del pedido con datos de entrega válidos') do
  @app.open_cart
  @app.start_checkout
  delivery = SauceDemo::VALID_DELIVERY
  @app.fill_checkout(delivery[:first_name], delivery[:last_name], delivery[:postal_code])
  @app.continue_checkout
  expect(@app.checkout_overview?).to be(true)
end

When('inicio el pago') do
  @app.start_checkout
end

Given('voy a la página de información de pago') do
  @app.open_cart
  @app.start_checkout
end

When('completo mis datos de entrega con nombre {string}, apellido {string} y código postal {string}') do |first_name, last_name, postal_code|
  @app.fill_checkout(first_name, last_name, postal_code)
end

When('continúo al siguiente paso') do
  @app.continue_checkout
end

When('continúo al resumen del pedido') do
  @app.continue_checkout
end

Given('avanzo por el pago con datos de entrega válidos') do
  @app.open_cart
  @app.start_checkout
  delivery = SauceDemo::VALID_DELIVERY
  @app.fill_checkout(delivery[:first_name], delivery[:last_name], delivery[:postal_code])
  @app.continue_checkout
end

When('actualizo la página') do
  @app.reload_page
end

Then('debería seguir en la página de resumen del pedido') do
  expect(@app.current_url).to include('/checkout-step-two.html')
  expect(@app.checkout_overview?).to be(true)
end

Then('debería ver el resumen del pedido') do
  expect(@app.current_url).to include('/checkout-step-two.html')
  expect(@app.checkout_overview?).to be(true)
end

Then('no debería ver el resumen del pedido') do
  expect(@app.checkout_overview?).to be(false)
  expect(@app).to be_checkout_information
end

Then('debería permanecer en la página de información de pago') do
  expect(@app).to be_checkout_information
  expect(@app.current_url).to include('/checkout-step-one.html')
end

Then('el subtotal de los productos debería ser {string}') do |amount|
  expect(@app.summary_value('subtotal-label')).to eq(amount)
end

Then('el impuesto debería ser {string}') do |amount|
  expect(@app.summary_value('tax-label')).to eq(amount)
end

Then('el total debería ser {string}') do |amount|
  expect(@app.summary_value('total-label')).to eq(amount)
end

Then('debería ver el método de pago {string}') do |method|
  expect(@app.payment_information).to eq(method)
end

Then('debería ver la información de envío {string}') do |shipping|
  expect(@app.shipping_information).to eq(shipping)
end

When('confirmo mi pedido') do
  @app.finish_checkout
end

Then('debería ver la confirmación {string}') do |message|
  expect(@app.confirmation_message).to eq(message)
end

When('cancelo el pago') do
  @app.cancel_checkout
end

Given('he completado la compra de {string}') do |product_name|
  @app.add_product(product_name)
  @app.open_cart
  @app.start_checkout
  delivery = SauceDemo::VALID_DELIVERY
  @app.fill_checkout(delivery[:first_name], delivery[:last_name], delivery[:postal_code])
  @app.continue_checkout
  @app.finish_checkout
  expect(@app.confirmation_message).to eq(SauceDemo::ORDER_CONFIRMATION)
end

When('continúo al siguiente paso sin completar mis datos') do
  @app.continue_checkout
end

Then('el mensaje de error ya no debería ser visible') do
  expect(@app.wait_for_no_error_message(wait: 5)).to be(true)
end
