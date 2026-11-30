Feature: Checkout
  In order to receive my order
  As a logged in shopper
  I want to complete the purchase and see the confirmation

  Background:
    Given I am logged in as "standard_user"

@smoke
  Scenario: Complete a purchase and verify the total
    Given I add the product "Sauce Labs Backpack" to the cart
    And I open the cart
    And I start the checkout
    And I fill the checkout form with first name "Luisa", last name "Perez" and postal code "12345"
    And I continue to the overview
    Then the item total should be "$29.99"
    And the tax should be "$2.40"
    And the total should be "$32.39"
    When I finish the checkout
    Then I should see the confirmation "Thank you for your order!"

  Scenario: Cancel the checkout from the overview
    Given I add the product "Sauce Labs Bike Light" to the cart
    And I open the cart
    And I start the checkout
    And I fill the checkout form with first name "Luisa", last name "Perez" and postal code "12345"
    And I continue to the overview
    When I cancel the checkout
    Then I should see the Products page

@resilience @session @independent
  Scenario: TC-03 - Order summary data persistence upon browser reload in checkout
    Given I add the product "Sauce Labs Backpack" to the cart
    And I navigate to the checkout information page
    And I fill the shipping info with first name "Carlos", last name "Santana" and postal code "28001"
    And I continue to the order overview
    When I reload the current browser page
    Then I should remain on the order overview page
    And the cart should contain the product "Sauce Labs Backpack"

@validation @checkout @boundary @independent
  Scenario: TC-04 - Validation error when last name is missing in checkout
    Given I add the product "Sauce Labs Onesie" to the cart
    And I navigate to the checkout information page
    When I fill the shipping info with first name "Ana", last name "" and postal code "45000"
    And I proceed to the next step
    Then I should see the error message "Error: Last Name is required"

@validation @checkout @boundary @independent
  Scenario: TC-05 - Validation error when postal code is missing in checkout
    Given I add the product "Sauce Labs Fleece Jacket" to the cart
    And I navigate to the checkout information page
    When I fill the shipping info with first name "Roberto", last name "Gomez" and postal code ""
    And I proceed to the next step
    Then I should see the error message "Error: Postal Code is required"

@validation @checkout @data-integrity @independent
  Scenario: TC-06 - Support and sanitization of special characters and alphanumeric international postal codes
    Given I add the product "Sauce Labs Bolt T-Shirt" to the cart
    And I navigate to the checkout information page
    When I fill the shipping info with first name "Jean-Luc", last name "O'Connor & Smith" and postal code "SW1A 1AA-90210"
    And I proceed to the next step
    Then the checkout should proceed to overview without validation errors
    And the item total and payment information should be displayed

@business-rules @calculation @smoke @independent
  Scenario: TC-10 - Mathematical consistency of subtotal, tax calculation and final total for multiple items
    Given I add the following products to the cart:
      | product                  | price |
      | Sauce Labs Backpack      | 29.99 |
      | Sauce Labs Bike Light    | 9.99  |
      | Sauce Labs Bolt T-Shirt  | 15.99 |
    And I advance through checkout with valid shipping details
    Then the item total should be "$55.97"
    And the tax should be "$4.48"
    And the total should be "$60.45"

@navigation @post-checkout @independent
  Scenario: TC-12 - Catalog reset and availability after completing an order (Back Home)
    Given I complete the purchase for "Sauce Labs Onesie" until the confirmation page
    When I click the "Back Home" button
    Then I should see the Products page
    And the shopping cart badge should not be displayed
    And all product catalog buttons should display "Add to cart"

@resilience @error-recovery @independent
  Scenario: TC-13 - Recovery of checkout flow after fixing validation errors
    Given I add the product "Sauce Labs Backpack" to the cart
    And I navigate to the checkout information page
    When I attempt to proceed with empty form fields
    Then I should see the error message "Error: First Name is required"
    When I rectify the error with first name "Elena", last name "Torres" and postal code "28013"
    And I proceed to the next step
    Then the validation error message should disappear
    And I should see the order overview page
