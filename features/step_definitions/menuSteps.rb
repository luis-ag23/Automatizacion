require_relative '../support/constants'

When('abro el menú') do
  @app.open_menu
end

When('cierro el menú') do
  @app.close_menu
end

Given('tengo el menú abierto') do
  @app.open_menu
end

Then('debería ver estas opciones del menú:') do |table|
  expected = table.hashes.map { |row| row['opción'] }
  expect(@app.menu_options).to match_array(expected)
end

Then('no debería ver las opciones del menú') do
  expect(@app.menu_closed?).to be(true)
end

When('elijo la opción "All Items" en el menú') do
  @app.click_all_items
end

When('elijo la opción "About" en el menú') do
  @app.click_about
end

When('elijo la opción "Reset App State" en el menú') do
  @app.reset_app_state
end

When('elijo la opción "Logout" en el menú') do
  @app.logout
end

Then('debería estar en el sitio web de Sauce Labs') do
  expect(@app.current_url).to start_with(SauceDemo::SAUCE_LABS_URL)
end

Given('he cerrado sesión desde el menú') do
  @app.open_menu
  @app.logout
end

When('uso el botón de retroceder del navegador') do
  @app.go_back
end
