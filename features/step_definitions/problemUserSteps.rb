require_relative '../support/constants'

When('observo las imágenes de los productos') do
  @product_images = @app.product_image_states
end

Then('estos productos deberían mostrar una imagen de reemplazo en su lugar:') do |table|
  table.hashes.map { |row| row['producto'] }.each do |product_name|
    image = @product_images.find { |item| item['name'] == product_name }
    expect(image).not_to be_nil, "No se encontró ninguna imagen para #{product_name}"
    expect(image['rendered']).to be(true), "La imagen de #{product_name} no se muestra"
    expect(image['placeholder']).to be(true), "Se muestra la imagen real de #{product_name}"
  end
end

Then('debería ver la página de error 404 de Sauce Labs') do
  expect(@app.current_url).to start_with(SauceDemo::SAUCE_LABS_ERROR_URL)
  expect(@app.page_title).to eq('Not Found')
  expect(@app.page_text).to include('Page Not Found')
end
