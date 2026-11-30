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
