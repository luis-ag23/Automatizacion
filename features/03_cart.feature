Feature: Shopping cart
  In order to review my selection
  As a logged in shopper
  I want to add, remove and keep products in my cart

  Background:
    Given I am logged in as "standard_user"

  Scenario: Remove a product from the cart
    Given I add the product "Sauce Labs Backpack" to the cart
    And I open the cart
    When I remove the product "Sauce Labs Backpack" from the cart
    Then the cart should be empty
    And the shopping cart badge should not be displayed

  Scenario: Continue shopping keeps the items in the cart
    Given I add the product "Sauce Labs Backpack" to the cart
    And I add the product "Sauce Labs Bike Light" to the cart
    And I open the cart
    When I continue shopping
    Then the shopping cart badge should show "2"
    When I open the cart
    Then the cart should contain 2 products

@validation
  Scenario: Checkout requires a first name
    Given I add the product "Sauce Labs Backpack" to the cart
    And I open the cart
    And I start the checkout
    When I fill the checkout form with first name "", last name "Doe" and postal code "12345"
    And I continue to the overview
    Then I should see the error message "Error: First Name is required"
