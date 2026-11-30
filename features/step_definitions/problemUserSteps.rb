When('I inspect the product image assets in the catalog') do
  @image_sources = @app.product_image_sources
end

Then('broken image references such as {string} should be detected') do |signature|
  has_broken = @image_sources.any? { |src| src.include?(signature) }
  expect(has_broken).to be(true)
end
