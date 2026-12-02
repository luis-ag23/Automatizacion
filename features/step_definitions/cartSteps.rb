When('I open the shopping cart') do
  @app.open_cart
end

When('I remove the product {string} from the cart') do |name|
  @app.remove_product(name)
end

Then('the cart should be empty') do
  expect(@app.cart_items).to be_empty
end

Then('the cart should contain {int} products') do |quantity|
  expect(@app.cart_items.size).to eq(quantity)
end

Then('the cart should contain {string} and {string}') do |item1, item2|
  expect(@app.cart_items).to match_array([item1, item2])
end

Then('the cart should contain exactly these products:') do |table|
  expected = table.hashes.map { |row| row['product'] }
  expect(@app.cart_items).to match_array(expected)
end

Then('the cart should contain the product {string}') do |product_name|
  expect(@app.cart_items).to include(product_name)
end

Then('I should see the product {string} in the cart') do |product_name|
  expect(@app.cart_items).to include(product_name)
end

When('I continue shopping') do
  @app.continue_shopping
end

Given('I have an empty shopping cart') do
  expect(@app.cart_badge_visible?).to be(false)
end

When('I try to start the checkout') do
  @app.start_checkout
end

Then('I cannot complete my purchase') do
  expect(@app.finish_button_visible?).to be(false)
end
