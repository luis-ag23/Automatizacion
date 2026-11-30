Feature: Side menu
  In order to manage my session and my cart
  As a logged in shopper
  I want to log out and reset the application state

  Background:
    Given I am logged in as "standard_user"

@smoke
  Scenario: Log out from the side menu
    When I open the side menu
    And I log out
    Then I should be on the login page

  Scenario: Reset the app state empties the cart
    Given I add the product "Sauce Labs Backpack" to the cart
    Then the shopping cart badge should show "1"
    When I open the side menu
    And I reset the app state
    Then the shopping cart badge should not be displayed

@security @session @navigation @independent
  Scenario: TC-02 - Prevent access to protected views using the browser back button after logout
    And I am on the products catalog page
    When I open the side menu and log out
    And I navigate back in the browser history
    Then I should not have access to the products catalog
    And I should remain on the login page with an invalidated session
