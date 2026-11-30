require 'rspec/expectations'
World(RSpec::Matchers)

Given('I am on the login page') do
  @app.open_login
end

Given('I am logged in as {string}') do |username|
  @app.login(username, 'secret_sauce')
  expect(@app).to be_products_page
end

When(/^I log in as "(.*?)" with password "(.*?)"$/) do |username, password|
  @app.login(username, password)
end

Then('I should see the Products page') do
  expect(@app).to be_products_page
end

Then('I should see the error message {string}') do |message|
  expect(@app.error_message).to eq(message)
end
