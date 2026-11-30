Feature: Product inventory
  In order to choose what to buy
  As a logged in shopper
  I want to browse, sort and inspect the product catalog

  Background:
    Given I am logged in as "standard_user"

  Scenario: The catalog shows all six products
    Then I should see 6 products in the catalog

  Scenario: Add a product to the cart from the catalog
    When I add the product "Sauce Labs Backpack" to the cart
    Then the shopping cart badge should show "1"

  Scenario Outline: Sort the catalog
    When I sort the products by "<option>"
    Then the products should be ordered by "<order>"

    Examples:
      | option              | order |
      | Name (A to Z)       | name  |
      | Price (low to high) | price |

  Scenario: View a product detail and go back
    When I open the detail of "Sauce Labs Backpack"
    Then I should see the detail page for "Sauce Labs Backpack"
    When I go back to the products list
    Then I should see the Products page

@ui-consistency @catalog @independent
  Scenario: TC-07 - Bidirectional button state synchronization between catalog and product detail
    When I open the detail of "Sauce Labs Bike Light"
    And I click "Add to cart" on the product detail page
    And I return to the products list
    Then the button for "Sauce Labs Bike Light" in the catalog should display "Remove"
    And the shopping cart badge should show "1"
    When I click "Remove" for "Sauce Labs Bike Light" from the catalog
    Then the product buttons should include "Add to cart"
    And the shopping cart badge should not be displayed

@ui-consistency @sorting @independent
  Scenario: TC-08 - Cart contents integrity when sorting products by descending price
    Given I add the product "Sauce Labs Onesie" to the cart
    And I add the product "Sauce Labs Fleece Jacket" to the cart
    When I sort the products by "Price (high to low)"
    Then the catalog products should be ordered by price descending
    And the shopping cart badge should show "2"
    When I open the cart
    Then the cart should contain "Sauce Labs Onesie" and "Sauce Labs Fleece Jacket"

@ui-consistency @sorting @independent
  Scenario: TC-09 - Reverse alphabetical catalog sorting (Z to A)
    When I sort the products by "Name (Z to A)"
    Then the first visible product should be "Test.allTheThings() T-Shirt (Red)"
    And the last visible product should be "Sauce Labs Backpack"
