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

When('I continue shopping') do
  @app.continue_shopping
end
