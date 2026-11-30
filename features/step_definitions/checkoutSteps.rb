When('I start the checkout') do
  @app.start_checkout
end

Given('I navigate to the checkout information page') do
  @app.open_cart
  @app.start_checkout
end

When('I fill the checkout form with first name {string}, last name {string} and postal code {string}') do |first_name, last_name, postal_code|
  @app.fill_checkout(first_name, last_name, postal_code)
end

Given(/^I fill the shipping info with first name "(.*?)", last name "(.*?)" and postal code "(.*?)"$/) do |first, last, zip|
  @app.fill_checkout(first, last, zip)
end

When('I proceed to the next step') do
  @app.continue_checkout
end

When('I continue to the overview') do
  @app.continue_checkout
end

Given('I continue to the order overview') do
  @app.continue_checkout
end

Given('I advance through checkout with valid shipping details') do
  @app.open_cart
  @app.start_checkout
  @app.fill_checkout('Test', 'User', '12345')
  @app.continue_checkout
end

When('I reload the current browser page') do
  @app.reload_page
end

Then('I should remain on the order overview page') do
  expect(@app.summary_value('subtotal-label')).not_to be_empty
end

Then('I should see the order overview page') do
  expect(@app.summary_value('subtotal-label')).not_to be_empty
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

Then('the checkout should proceed to overview without validation errors') do
  expect(@app.has_error_message?).to be(false)
end

Then('the item total and payment information should be displayed') do
  expect(@app.summary_value('subtotal-label')).not_to be_empty
  expect(@app.summary_value('total-label')).not_to be_empty
end

When('I finish the checkout') do
  @app.finish_checkout
end

Then('I should see the confirmation {string}') do |message|
  expect(@app.confirmation_message).to eq(message)
end

When('I cancel the checkout') do
  @app.cancel_checkout
end

Given('I complete the purchase for {string} until the confirmation page') do |product_name|
  @app.add_product(product_name)
  @app.open_cart
  @app.start_checkout
  @app.fill_checkout('Test', 'User', '12345')
  @app.continue_checkout
  @app.finish_checkout
  expect(@app.confirmation_message).to eq('Thank you for your order!')
end

When('I click the {string} button') do |_button_name|
  @app.back_home
end

When('I attempt to proceed with empty form fields') do
  @app.continue_checkout
end

When('I rectify the error with first name {string}, last name {string} and postal code {string}') do |first, last, zip|
  @app.fill_checkout(first, last, zip)
end

Then('the validation error message should disappear') do
  expect(@app.has_error_message?).to be(false)
end
