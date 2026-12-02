Feature: Shopping cart
  In order to review my selection
  As a shopper who has signed in
  I want to add, remove and keep products in my cart

  Background:
    Given I am on the login page
    And I enter the username "standard_user" in the username field
    And I enter the password "secret_sauce" in the password field
    And I click the Login button
    And I am on the products page

  Scenario: Remove a product from the cart
    Given I add the product "Sauce Labs Backpack" to the cart
    And I open the shopping cart
    When I remove the product "Sauce Labs Backpack" from the cart
    Then the cart should be empty
    And I should not see any product quantity in the shopping cart icon

  Scenario: Continue shopping keeps the items in the cart
    Given I add the product "Sauce Labs Backpack" to the cart
    And I add the product "Sauce Labs Bike Light" to the cart
    And I open the shopping cart
    When I continue shopping
    Then I should see the quantity "2" in the shopping cart icon

  Scenario: The cart still has my products when I come back
    Given I add the product "Sauce Labs Backpack" to the cart
    And I add the product "Sauce Labs Bike Light" to the cart
    And I open the shopping cart
    And I continue shopping
    When I open the shopping cart
    Then the cart should contain exactly these products:
      | product               |
      | Sauce Labs Backpack   |
      | Sauce Labs Bike Light |

  @edge-case @empty-state @independent
  Scenario: TC-11 - An empty cart does not allow completing an order
    Given I have an empty shopping cart
    And I open the shopping cart
    When I try to start the checkout
    Then I should not see the order summary
    And I cannot complete my purchase
