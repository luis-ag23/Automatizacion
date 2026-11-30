Feature: Side menu
  In order to manage my session and navigation
  As a logged in shopper
  I want to use the side menu to navigate, reset state, and end my session

  Background:
    Given I am logged in as "standard_user"

  @smoke @navigation
  Scenario: CA01 - Open and close the side menu
    When I open the side menu
    Then the side menu should be visible
    When I close the side menu
    Then the side menu should be hidden

  @navigation
  Scenario: CA02 - All Items redirects to the product catalog
    When I open the detail of "Sauce Labs Backpack"
    And I open the side menu
    And I click All Items in the side menu
    Then I should see the Products page

  @navigation
  Scenario: CA03 - About redirects to Sauce Labs for standard user
    When I open the side menu
    And I click About in the side menu
    Then I should be redirected to "https://saucelabs.com/"

  @smoke @state
  Scenario: CA04 - Reset App State empties the cart
    Given I add the product "Sauce Labs Backpack" to the cart
    Then the shopping cart badge should show "1"
    When I open the side menu
    And I reset the app state
    Then the shopping cart badge should not be displayed
    When I open the cart
    Then the cart should be empty

  @smoke @security @session
  Scenario: CA05 - Logout returns to login and blocks protected access
    When I open the side menu
    And I log out
    Then I should be on the login page
    When I navigate back in the browser history
    Then I should not have access to the products catalog
    And I should remain on the login page with an invalidated session
