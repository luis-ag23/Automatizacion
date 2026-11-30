When('I start the checkout') do
  @app.start_checkout
end

When('I fill the checkout form with first name {string}, last name {string} and postal code {string}') do |first_name, last_name, postal_code|
  @app.fill_checkout(first_name, last_name, postal_code)
end

When('I continue to the overview') do
  @app.continue_checkout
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

When('I finish the checkout') do
  @app.finish_checkout
end

Then('I should see the confirmation {string}') do |message|
  expect(@app.confirmation_message).to eq(message)
end

When('I cancel the checkout') do
  @app.cancel_checkout
end
