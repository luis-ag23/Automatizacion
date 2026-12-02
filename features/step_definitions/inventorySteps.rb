Given('I am looking at the detail of {string}') do |name|
  @app.open_product(name)
end

When('I look at the list of products') do
  @catalog_products = @app.product_names
end

Then('I should see exactly these products in the catalog:') do |table|
  expected = table.hashes.map { |row| row['product'] }
  expect(@catalog_products).to match_array(expected)
end

Given('I have added the following products to the cart:') do |table|
  table.hashes.each do |row|
    @app.add_product(row['product'])
  end
end

Given('I have added the product {string} to the cart') do |name|
  @app.add_product(name)
end

When('I add the product {string} to the cart') do |name|
  @app.add_product(name)
end

Then('I should see the quantity {string} in the shopping cart icon') do |quantity|
  expect(@app.cart_badge).to eq(quantity)
end

Then('I should not see any product quantity in the shopping cart icon') do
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

Then('the catalog products should be ordered by price descending') do
  prices = @app.product_prices
  expect(prices).to eq(prices.sort.reverse)
end

Then('the first visible product should be {string}') do |first_item|
  expect(@app.product_names.first).to eq(first_item)
end

Then('the last visible product should be {string}') do |last_item|
  expect(@app.product_names.last).to eq(last_item)
end

When('I open the detail of {string}') do |name|
  @app.open_product(name)
end

Then('I should see the detail page for {string}') do |name|
  expect(@app.detail_name).to eq(name)
end

When('I add the product from the detail page') do
  @app.add_to_cart_detail
end

When('I go back to the products list') do
  @app.back_to_products
end

Then('the button for {string} in the catalog should display {string}') do |product_name, expected_text|
  expect(@app.button_text_for_product(product_name)).to eq(expected_text)
end

When('I remove the product {string} from the catalog') do |product_name|
  @app.remove_from_catalog(product_name)
end

Then('all product catalog buttons should display {string}') do |expected_label|
  labels = @app.all_product_buttons
  expect(labels).to eq(Array.new(6, expected_label))
end
