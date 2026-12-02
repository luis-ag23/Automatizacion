module SauceDemo
  LOGIN_URL = 'https://www.saucedemo.com/'.freeze
  SAUCE_LABS_URL = 'https://saucelabs.com/'.freeze
  SAUCE_LABS_ERROR_URL = 'https://saucelabs.com/error/404'.freeze
  ORDER_CONFIRMATION = 'Thank you for your order!'.freeze
  SORT_ERROR_ALERT = 'Sorting is broken! This error has been reported to Backtrace.'.freeze

  STANDARD_CATALOG = {
    'Sauce Labs Backpack' => '$29.99',
    'Sauce Labs Bike Light' => '$9.99',
    'Sauce Labs Bolt T-Shirt' => '$15.99',
    'Sauce Labs Fleece Jacket' => '$49.99',
    'Sauce Labs Onesie' => '$7.99',
    'Test.allTheThings() T-Shirt (Red)' => '$15.99'
  }.freeze

  # Delivery details used by the setup steps that do not exercise validation.
  VALID_DELIVERY = {
    first_name: 'Test',
    last_name: 'User',
    postal_code: '12345'
  }.freeze
end
