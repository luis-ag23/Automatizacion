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
