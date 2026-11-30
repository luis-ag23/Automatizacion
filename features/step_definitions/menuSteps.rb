When('I open the side menu') do
  @app.open_menu
end

When('I close the side menu') do
  @app.close_menu
end

Then('the side menu should be visible') do
  expect(@app.menu_open?).to be(true)
end

Then('the side menu should be hidden') do
  expect(@app.menu_closed?).to be(true)
end

When('I click All Items in the side menu') do
  @app.click_all_items
end

When('I click About in the side menu') do
  @app.click_about
end

Then('I should be redirected to {string}') do |expected_url|
  expect(@app.current_url).to start_with(expected_url)
end

When('I log out') do
  @app.logout
end

When('I open the side menu and log out') do
  @app.open_menu
  @app.logout
end

When('I navigate back in the browser history') do
  @app.go_back
end

Then('I should not have access to the products catalog') do
  expect(@app.products_page?).to be(false)
end

Then('I should remain on the login page with an invalidated session') do
  expect(@app).to be_login_page
end

When('I reset the app state') do
  @app.reset_app_state
end

Then('I should be on the login page') do
  expect(@app).to be_login_page
end
