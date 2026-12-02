Feature: Product inventory
  In order to choose what to buy
  As a shopper who has signed in
  I want to look at the products and pick the ones I like

  Background:
    Given I am on the login page
    And I enter the username "standard_user" in the username field
    And I enter the password "secret_sauce" in the password field
    And I click the Login button
    And I am on the products page

  Scenario: The catalog shows all six products
    When I look at the list of products
    Then I should see exactly these products in the catalog:
      | product                           |
      | Sauce Labs Backpack               |
      | Sauce Labs Bike Light             |
      | Sauce Labs Bolt T-Shirt           |
      | Sauce Labs Fleece Jacket          |
      | Sauce Labs Onesie                 |
      | Test.allTheThings() T-Shirt (Red) |

  Scenario: Add a product to the cart from the catalog
    When I add the product "Sauce Labs Backpack" to the cart
    Then I should see the quantity "1" in the shopping cart icon

  Scenario Outline: Sort the catalog
    When I sort the products by "<option>"
    Then the products should be ordered by "<order>"

    Examples:
      | option              | order |
      | Name (A to Z)       | name  |
      | Price (low to high) | price |

  Scenario: View a product detail
    When I open the detail of "Sauce Labs Backpack"
    Then I should see the detail page for "Sauce Labs Backpack"

  Scenario: Go back to the products list from a product detail
    Given I am looking at the detail of "Sauce Labs Backpack"
    When I go back to the products list
    Then I should see the products page

  @ui-consistency @catalog @independent
  Scenario: TC-07a - Adding a product from its detail page updates the catalog
    When I open the detail of "Sauce Labs Bike Light"
    And I add the product from the detail page
    And I go back to the products list
    Then the button for "Sauce Labs Bike Light" in the catalog should display "Remove"
    And I should see the quantity "1" in the shopping cart icon

  @ui-consistency @catalog @independent
  Scenario: TC-07b - Removing a product from the catalog updates its button
    Given I add the product "Sauce Labs Bike Light" to the cart
    When I remove the product "Sauce Labs Bike Light" from the catalog
    Then the button for "Sauce Labs Bike Light" in the catalog should display "Add to cart"
    And I should not see any product quantity in the shopping cart icon

  @ui-consistency @sorting @independent
  Scenario: TC-08a - Sorting the catalog by descending price keeps the cart count
    Given I add the product "Sauce Labs Onesie" to the cart
    And I add the product "Sauce Labs Fleece Jacket" to the cart
    When I sort the products by "Price (high to low)"
    Then the catalog products should be ordered by price descending
    And I should see the quantity "2" in the shopping cart icon

  @ui-consistency @sorting @independent
  Scenario: TC-08b - Sorting the catalog does not change the products in the cart
    Given I add the product "Sauce Labs Onesie" to the cart
    And I add the product "Sauce Labs Fleece Jacket" to the cart
    And I sort the products by "Price (high to low)"
    When I open the shopping cart
    Then the cart should contain "Sauce Labs Onesie" and "Sauce Labs Fleece Jacket"

  @ui-consistency @sorting @independent
  Scenario: TC-09 - Reverse alphabetical catalog sorting (Z to A)
    When I sort the products by "Name (Z to A)"
    Then the first visible product should be "Test.allTheThings() T-Shirt (Red)"
    And the last visible product should be "Sauce Labs Backpack"
