Feature: Menu
  In order to move around the store and manage my session
  As a shopper who has signed in
  I want to use the menu at the top of the page

  Background:
    Given I am on the login page
    And I enter the username "standard_user" in the username field
    And I enter the password "secret_sauce" in the password field
    And I click the Login button
    And I am on the products page

  @smoke @navigation
  Scenario: CA01a - Open the menu
    When I open the menu
    Then I should see these menu options:
      | option          |
      | All Items       |
      | Dynamic Catalog |
      | About           |
      | Logout          |
      | Reset App State |

  @smoke @navigation
  Scenario: CA01b - Close the menu
    Given I have the menu open
    When I close the menu
    Then I should not see the menu options

  @navigation
  Scenario: CA02 - All Items takes me back to the products page
    Given I am looking at the detail of "Sauce Labs Backpack"
    When I open the menu
    And I choose All Items in the menu
    Then I should see the products page

  @navigation
  Scenario: CA03 - About takes me to the Sauce Labs website
    When I open the menu
    And I choose About in the menu
    Then I should be on the Sauce Labs website

  @smoke @state
  Scenario: CA04a - Reset App State removes the product quantity from the cart icon
    Given I add the product "Sauce Labs Backpack" to the cart
    When I open the menu
    And I choose Reset App State in the menu
    Then I should not see any product quantity in the shopping cart icon

  @smoke @state
  Scenario: CA04b - Reset App State empties the cart
    Given I add the product "Sauce Labs Backpack" to the cart
    And I open the menu
    And I choose Reset App State in the menu
    When I open the shopping cart
    Then the cart should be empty

  @smoke @security @session
  Scenario: CA05 - Logout returns to the login page
    When I open the menu
    And I choose Logout in the menu
    Then I should see the login page

  @security @session
  Scenario: CA05b - After logout, the back button does not give access to the products page
    Given I have signed out from the menu
    When I use the browser's back button
    Then I should see the login page
    And I should not be able to see the list of products
