require_relative '../support/constants'

When('I open the menu') do
  @app.open_menu
end

When('I close the menu') do
  @app.close_menu
end

Given('I have the menu open') do
  @app.open_menu
end

Then('I should see these menu options:') do |table|
  expected = table.hashes.map { |row| row['option'] }
  expect(@app.menu_options).to match_array(expected)
end

Then('I should not see the menu options') do
  expect(@app.menu_closed?).to be(true)
end

When('I choose All Items in the menu') do
  @app.click_all_items
end

When('I choose About in the menu') do
  @app.click_about
end

When('I choose Reset App State in the menu') do
  @app.reset_app_state
end

When('I choose Logout in the menu') do
  @app.logout
end

Then('I should be on the Sauce Labs website') do
  expect(@app.current_url).to start_with(SauceDemo::SAUCE_LABS_URL)
end

Given('I have signed out from the menu') do
  @app.open_menu
  @app.logout
end

When("I use the browser's back button") do
  @app.go_back
end
