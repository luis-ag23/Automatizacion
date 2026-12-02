require 'rspec/expectations'
World(RSpec::Matchers)

Given('I am on the login page') do
  @app.open_login
end

Given('I am a visitor who has not signed in') do
  @app.open_login
end

Given('I enter the username {string} in the username field') do |username|
  @login_username = username
  @app.enter_username(username)
end

Given('I enter the password {string} in the password field') do |password|
  @login_password = password
  @app.enter_password(password)
end

Given('I click the Login button') do
  @app.click_login
  next if @app.products_page?(wait: 10) || @app.has_error_message?

  # A slow account can ignore the first submit; retry from the login form.
  2.times do
    break unless @app.login_page?(wait: 2)

    @app.enter_username(@login_username)
    @app.enter_password(@login_password)
    @app.click_login_with_js
    break if @app.products_page?(wait: 15) || @app.has_error_message?
  end
end

Then('I am on the products page') do
  expect(@app.products_page?(wait: 30)).to be(true)
end

When('I sign in with the username {string} and the password {string}') do |username, password|
  @app.login(username, password)
end

When('I try to open the products page directly') do
  @app.visit_path('/inventory.html')
end

Then('I should see the login page') do
  expect(@app).to be_login_page
end

Then('I should remain on the login page') do
  expect(@app).to be_login_page
end

Then('I should be taken back to the login page') do
  expect(@app).to be_login_page
end

Then('I should see the products page') do
  expect(@app.products_page?(wait: 30)).to be(true)
end

Then('I should see the error message {string}') do |message|
  expect(@app.error_message).to eq(message)
end

Then('I should not be able to see the list of products') do
  expect(@app).not_to be_products_page
end

Then('I should not be able to enter the store') do
  expect(@app).to be_login_page
  expect(@app).not_to be_products_page
end
