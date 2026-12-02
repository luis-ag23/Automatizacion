@integrity @visual-regression
Feature: Product pictures
  In order to notice when a product picture is not displayed correctly
  As a shopper
  I want to see the product pictures as they were designed

  Scenario: TC-15 - The product pictures are not the real ones for the problem user
    Given I am on the login page
    And I enter the username "problem_user" in the username field
    And I enter the password "secret_sauce" in the password field
    And I click the Login button
    And I am on the products page
    When I look at the product pictures
    Then these products should show a placeholder picture instead:
      | product                           |
      | Sauce Labs Backpack               |
      | Sauce Labs Bike Light             |
      | Sauce Labs Bolt T-Shirt           |
      | Sauce Labs Fleece Jacket          |
      | Sauce Labs Onesie                 |
      | Test.allTheThings() T-Shirt (Red) |
