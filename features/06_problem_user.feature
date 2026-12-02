@integrity @visual-regression
Feature: Product pictures
  In order to notice when a product picture is not displayed correctly
  As a shopper
  I want to see the product pictures as they were designed

  Scenario: TC-15 - Some product pictures do not load for the problem user
    Given I am on the login page
    And I enter the username "problem_user" in the username field
    And I enter the password "secret_sauce" in the password field
    And I click the Login button
    And I am on the products page
    When I look at the product pictures
    Then at least one product picture should not load
