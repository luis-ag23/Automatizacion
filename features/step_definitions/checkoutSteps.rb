require_relative '../support/constants'

When('I start the checkout') do
  @app.start_checkout
end

Given('I go to the checkout information page') do
  @app.open_cart
  @app.start_checkout
end

When('I fill in my delivery details with first name {string}, last name {string} and postal code {string}') do |first_name, last_name, postal_code|
  @app.fill_checkout(first_name, last_name, postal_code)
end

When('I continue to the next step') do
  @app.continue_checkout
end

When('I continue to the order overview') do
  @app.continue_checkout
end

Given('I advance through checkout with valid delivery details') do
  @app.open_cart
  @app.start_checkout
  delivery = SauceDemo::VALID_DELIVERY
  @app.fill_checkout(delivery[:first_name], delivery[:last_name], delivery[:postal_code])
  @app.continue_checkout
end

When('I refresh the page') do
  @app.reload_page
end

Then('I should still be on the order overview page') do
  expect(@app.checkout_overview?).to be(true)
end

Then('I should see the order summary') do
  expect(@app.checkout_overview?).to be(true)
end

Then('I should not see the order summary') do
  expect(@app.checkout_overview?).to be(false)
end

Then('I should remain on the checkout information page') do
  expect(@app.checkout_information?).to be(true)
end

Then('the item total should be {string}') do |amount|
  expect(@app.summary_value('subtotal-label')).to eq(amount)
end

Then('the tax should be {string}') do |amount|
  expect(@app.summary_value('tax-label')).to eq(amount)
end

Then('the total should be {string}') do |amount|
  expect(@app.summary_value('total-label')).to eq(amount)
end

Then('I should see the payment method {string}') do |method|
  expect(@app.payment_information).to eq(method)
end

When('I confirm my order') do
  @app.finish_checkout
end

Then('I should see the confirmation {string}') do |message|
  expect(@app.confirmation_message).to eq(message)
end

When('I cancel the checkout') do
  @app.cancel_checkout
end

Given('I have completed the purchase of {string}') do |product_name|
  @app.add_product(product_name)
  @app.open_cart
  @app.start_checkout
  delivery = SauceDemo::VALID_DELIVERY
  @app.fill_checkout(delivery[:first_name], delivery[:last_name], delivery[:postal_code])
  @app.continue_checkout
  @app.finish_checkout
  expect(@app.confirmation_message).to eq(SauceDemo::ORDER_CONFIRMATION)
end

When('I continue to the next step without filling in my details') do
  @app.continue_checkout
end

Then('the error message should no longer be visible') do
  expect(@app.has_error_message?).to be(false)
end
