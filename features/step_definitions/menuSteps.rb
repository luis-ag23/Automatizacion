When('I open the side menu') do
  @app.open_menu
end

When('I log out') do
  @app.logout
end

When('I reset the app state') do
  @app.reset_app_state
end

Then('I should be on the login page') do
  expect(@app).to be_login_page
end
