When('I open the cart') do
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
  items = @app.cart_items
  expect(items).to include(item1, item2)
end

Then('the cart should contain the product {string}') do |product_name|
  expect(@app.cart_items).to include(product_name)
end

When('I continue shopping') do
  @app.continue_shopping
end

Given('I verify the shopping cart is completely empty') do
  expect(@app.cart_badge_visible?).to be(false)
end

Then('starting checkout from an empty cart should not permit completing an order') do
  @app.start_checkout
  expect(@app).not_to be_products_page
end
