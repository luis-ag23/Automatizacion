Then('I should see {int} products in the catalog') do |quantity|
  expect(@app.product_count).to eq(quantity)
end

When('I add the product {string} to the cart') do |name|
  @app.add_product(name)
end

Then('the shopping cart badge should show {string}') do |quantity|
  expect(@app.cart_badge).to eq(quantity)
end

Then('the shopping cart badge should not be displayed') do
  expect(@app.cart_badge_visible?).to be(false)
end

When('I sort the products by {string}') do |option|
  @app.sort_by(option)
end

Then('the products should be ordered by {string}') do |order|
  case order
  when 'name'
    names = @app.product_names
    expect(names).to eq(names.sort)
  when 'price'
    prices = @app.product_prices
    expect(prices).to eq(prices.sort)
  else
    raise "Unknown order: #{order}"
  end
end

When('I open the detail of {string}') do |name|
  @app.open_product(name)
end

Then('I should see the detail page for {string}') do |name|
  expect(@app.detail_name).to eq(name)
end

When('I go back to the products list') do
  @app.back_to_products
end
