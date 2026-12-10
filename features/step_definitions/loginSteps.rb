require 'uri'
require 'rspec/expectations'
require_relative '../support/constants'
World(RSpec::Matchers)

Given('estoy en la página de inicio de sesión') do
  @app.open_login
end

Given('soy un visitante que no ha iniciado sesión') do
  @app.open_login
end

Given('he iniciado sesión como comprador estándar') do
  @app.submit_login('standard_user', 'secret_sauce')
  expect(@app.products_page?(wait: 45)).to be(true),
    "Se esperaba el catálogo tras iniciar sesión; estado observado: #{@app.product_catalog_summary.inspect}"
end

Given('ingreso el usuario {string} en el campo de usuario') do |username|
  @login_username = username
  @app.enter_username(username)
end

Given('ingreso la contraseña {string} en el campo de contraseña') do |password|
  @login_password = password
  @app.enter_password(password)
end

Given('hago clic en el botón de iniciar sesión') do
  @app.click_login
end

Then('estoy en la página de productos') do
  expect(@app.products_page?(wait: 45)).to be(true),
    "Se esperaba estar en el catálogo de productos; estado observado: #{@app.product_catalog_summary.inspect}"
end

Then('debería estar en el catálogo de productos con el encabezado {string} y exactamente {int} productos visibles') do |expected_heading, expected_count|
  summary = @app.product_catalog_summary
  actual_path = URI.parse(summary[:url]).path

  expect(actual_path).to eq(SauceDemo::INVENTORY_PATH),
    "La ruta debería identificar el catálogo; URL observada: #{summary[:url]}"
  expect(summary[:heading]).to eq(expected_heading),
    "El encabezado debería ubicar al comprador en el catálogo; estado observado: #{summary.inspect}"
  expect(summary[:inventory_visible]).to be(true),
    "La lista del catálogo debería estar visible; estado observado: #{summary.inspect}"
  expect(summary[:products].size).to eq(expected_count),
    "El catálogo debería mostrar #{expected_count} productos; se encontraron #{summary[:products].size}: #{summary[:products].inspect}"
end

When('inicio sesión con el usuario {string} y la contraseña {string}') do |username, password|
  @app.login(username, password)
end

When('intento abrir la página de productos directamente') do
  @app.visit_path('/inventory.html')
end

Then('debería ver la página de inicio de sesión') do
  expect(@app).to be_login_page
  expect(URI.parse(@app.current_url).path).to eq('/')
end

Then('debería permanecer en la página de inicio de sesión') do
  expect(@app).to be_login_page
  expect(URI.parse(@app.current_url).path).to eq('/')
end

Then('deberían llevarme de vuelta a la página de inicio de sesión') do
  expect(@app).to be_login_page
  expect(URI.parse(@app.current_url).path).to eq('/')
end

Then('debería ver la página de productos') do
  expect(@app.products_page?(wait: 45)).to be(true),
    "Se esperaba estar en el catálogo de productos; estado observado: #{@app.product_catalog_summary.inspect}"
  expect(URI.parse(@app.current_url).path).to eq(SauceDemo::INVENTORY_PATH),
    "La URL debería corresponder al catálogo; URL observada: #{@app.current_url}"
end

Then('debería ver el mensaje de error {string}') do |message|
  expect(@app.error_message).to eq(message)
end

Then('no debería poder ver la lista de productos') do
  expect(@app).to be_login_page
  expect(@app).not_to be_products_page
end

Then('no debería poder entrar a la tienda') do
  expect(@app).to be_login_page
  expect(@app).not_to be_products_page
end

When('cierro el mensaje de error de inicio de sesión') do
  @app.dismiss_error_message
end

Then('el mensaje de error de inicio de sesión ya no debería ser visible') do
  expect(@app.has_error_message?(wait: 1)).to be(false)
end
