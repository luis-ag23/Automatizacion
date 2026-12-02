When('I look at the product pictures') do
  @image_sources = @app.product_image_sources
end

Then('at least one product picture should not load') do
  has_broken_image = @image_sources.any? { |src| src.include?('sl-404') }
  expect(has_broken_image).to be(true)
end
