When('I open the side menu') do
  @app.open_menu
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
