Feature: Login
  In order to buy products online
  As a Swag Labs shopper
  I want to sign in with my credentials

  @smoke
  Scenario: Successful login with a standard user
    Given I am on the login page
    When I enter the username "standard_user" in the username field
    And I enter the password "secret_sauce" in the password field
    And I click the Login button
    Then I should see the products page
    And I should not see any product quantity in the shopping cart icon

  @validation
  Scenario Outline: Login shows a clear message when the information is not valid
    Given I am on the login page
    When I sign in with the username "<user>" and the password "<password>"
    Then I should see the error message "<error>"
    And I should remain on the login page
    And I should not be able to enter the store

    Examples:
      | user            | password       | error                                                                     |
      | locked_out_user | secret_sauce   | Epic sadface: Sorry, this user has been locked out.                       |
      | standard_user   | wrong_password | Epic sadface: Username and password do not match any user in this service |
      |                 | secret_sauce   | Epic sadface: Username is required                                        |
      | standard_user   |                | Epic sadface: Password is required                                        |

  @security @unauthenticated @independent
  Scenario: TC-01 - A visitor who has not signed in cannot open the products page directly
    Given I am a visitor who has not signed in
    When I try to open the products page directly
    Then I should be taken back to the login page
    And I should see the error message "Epic sadface: You can only access '/inventory.html' when you are logged in."
    And I should not be able to see the list of products

  @performance @user-profile @independent
  Scenario: TC-14 - A shopper with a slow account can still see the products page
    Given I am on the login page
    When I enter the username "performance_glitch_user" in the username field
    And I enter the password "secret_sauce" in the password field
    And I click the Login button
    Then I should see the products page

  @performance @user-profile @independent
  Scenario: TC-14b - A shopper with a slow account can still add a product to the cart
    Given I am on the login page
    And I enter the username "performance_glitch_user" in the username field
    And I enter the password "secret_sauce" in the password field
    And I click the Login button
    And I am on the products page
    When I add the product "Sauce Labs Backpack" to the cart
    And I open the shopping cart
    Then I should see the product "Sauce Labs Backpack" in the cart
