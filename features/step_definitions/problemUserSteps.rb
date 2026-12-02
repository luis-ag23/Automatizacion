When('I look at the product pictures') do
  @product_images = @app.product_image_states
end

Then('these products should show a placeholder picture instead:') do |table|
  table.hashes.map { |row| row['product'] }.each do |product_name|
    image = @product_images.find { |item| item['name'] == product_name }
    expect(image).not_to be_nil, "No picture was found for #{product_name}"
    expect(image['rendered']).to be(true), "The picture for #{product_name} is not displayed"
    expect(image['placeholder']).to be(true), "The real picture is shown for #{product_name}"
  end
end
