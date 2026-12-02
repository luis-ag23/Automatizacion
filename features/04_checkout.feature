Feature: Checkout
  In order to receive my order
  As a shopper who has signed in
  I want to complete the purchase and see the confirmation

  Background:
    Given I am on the login page
    And I enter the username "standard_user" in the username field
    And I enter the password "secret_sauce" in the password field
    And I click the Login button
    And I am on the products page

  @smoke
  Scenario: Review the order total before paying
    Given I have added the product "Sauce Labs Backpack" to the cart
    And I open the shopping cart
    And I start the checkout
    And I fill in my delivery details with first name "Luisa", last name "Perez" and postal code "12345"
    When I continue to the order overview
    Then the item total should be "$29.99"
    And the tax should be "$2.40"
    And the total should be "$32.39"

  @smoke
  Scenario: Complete the purchase and see the confirmation
    Given I have added the product "Sauce Labs Backpack" to the cart
    And I open the shopping cart
    And I start the checkout
    And I fill in my delivery details with first name "Luisa", last name "Perez" and postal code "12345"
    And I continue to the order overview
    When I confirm my order
    Then I should see the confirmation "Thank you for your order!"

  Scenario: Cancel the checkout from the overview
    Given I have added the product "Sauce Labs Bike Light" to the cart
    And I open the shopping cart
    And I start the checkout
    And I fill in my delivery details with first name "Luisa", last name "Perez" and postal code "12345"
    And I continue to the order overview
    When I cancel the checkout
    Then I should see the products page

  @resilience @session @independent
  Scenario: TC-03 - The order summary is still there after refreshing the page
    Given I have added the product "Sauce Labs Backpack" to the cart
    And I go to the checkout information page
    And I fill in my delivery details with first name "Carlos", last name "Santana" and postal code "28001"
    And I continue to the order overview
    When I refresh the page
    Then I should still be on the order overview page
    And the cart should contain the product "Sauce Labs Backpack"

  @validation @checkout @boundary @independent
  Scenario Outline: TC-04 - The checkout asks me to complete the missing information
    Given I have added the product "Sauce Labs Onesie" to the cart
    And I go to the checkout information page
    When I fill in my delivery details with first name "<first name>", last name "<last name>" and postal code "<postal code>"
    And I continue to the next step
    Then I should see the error message "<error>"
    And I should remain on the checkout information page
    And I should not see the order summary

    Examples:
      | first name | last name | postal code | error                          |
      | Ana        |           | 45000       | Error: Last Name is required   |
      | Roberto    | Gomez     |             | Error: Postal Code is required |
      |            | Torres    | 28013       | Error: First Name is required  |

  @validation @checkout @data-integrity @independent
  Scenario: TC-06 - Names with special characters and international postal codes are accepted
    Given I have added the product "Sauce Labs Bolt T-Shirt" to the cart
    And I go to the checkout information page
    When I fill in my delivery details with first name "Jean-Luc", last name "O'Connor & Smith" and postal code "SW1A 1AA-90210"
    And I continue to the next step
    Then I should see the order summary
    And I should see the payment method "SauceCard #31337"
    And the total should be "$17.27"

  @business-rules @calculation @smoke @independent
  Scenario: TC-10 - The item total, tax and final total are correct for several products
    Given I have added the following products to the cart:
      | product                 | price |
      | Sauce Labs Backpack     | 29.99 |
      | Sauce Labs Bike Light   | 9.99  |
      | Sauce Labs Bolt T-Shirt | 15.99 |
    And I advance through checkout with valid delivery details
    Then the item total should be "$55.97"
    And the tax should be "$4.48"
    And the total should be "$60.45"

  @navigation @post-checkout @independent
  Scenario: TC-12 - After completing an order I can return to the catalog
    Given I have completed the purchase of "Sauce Labs Onesie"
    When I go back to the products list
    Then I should see the products page
    And I should not see any product quantity in the shopping cart icon
    And all product catalog buttons should display "Add to cart"

  @resilience @error-recovery @independent
  Scenario: TC-13a - The checkout tells me which information is missing
    Given I have added the product "Sauce Labs Backpack" to the cart
    And I go to the checkout information page
    When I continue to the next step without filling in my details
    Then I should see the error message "Error: First Name is required"
    And I should remain on the checkout information page

  @resilience @error-recovery @independent
  Scenario: TC-13b - I can continue after correcting the missing information
    Given I have added the product "Sauce Labs Backpack" to the cart
    And I go to the checkout information page
    And I continue to the next step without filling in my details
    When I fill in my delivery details with first name "Elena", last name "Torres" and postal code "28013"
    And I continue to the next step
    Then the error message should no longer be visible
    And I should see the order summary
