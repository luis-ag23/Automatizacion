module SauceDemo
  LOGIN_URL = 'https://www.saucedemo.com/'.freeze
  SAUCE_LABS_URL = 'https://saucelabs.com/'.freeze
  ORDER_CONFIRMATION = 'Thank you for your order!'.freeze

  # Delivery details used by the setup steps that do not exercise validation.
  VALID_DELIVERY = {
    first_name: 'Test',
    last_name: 'User',
    postal_code: '12345'
  }.freeze
end
