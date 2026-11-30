Feature: Login
  In order to buy products online
  As a Swag Labs shopper
  I want to sign in with my credentials

@smoke
  Scenario: Successful login with a standard user
    Given I am on the login page
    When I log in as "standard_user" with password "secret_sauce"
    Then I should see the Products page
    And the shopping cart badge should not be displayed

@validation
  Scenario Outline: Login validation errors
    Given I am on the login page
    When I log in as "<user>" with password "<password>"
    Then I should see the error message "<error>"

    Examples:
      | user            | password      | error                                                                 |
      | locked_out_user | secret_sauce  | Epic sadface: Sorry, this user has been locked out.                    |
      | standard_user   | wrong_password| Epic sadface: Username and password do not match any user in this service |
      |                 | secret_sauce  | Epic sadface: Username is required                                     |

@validation
  Scenario: Login without a password
    Given I am on the login page
    When I log in as "standard_user" with password ""
    Then I should see the error message "Epic sadface: Password is required"

@security @unauthenticated @independent
  Scenario: TC-01 - Prevent direct URL access to protected pages without an active session
    Given I am an unauthenticated user
    When I directly visit the URL "/inventory.html"
    Then I should be redirected to the login page
    And I should see the error message "Epic sadface: You can only access '/inventory.html' when you are logged in."

@performance @user-profile @independent
  Scenario: TC-14 - Functional resilience under latency using performance glitch user
    Given I am logged in as "performance_glitch_user"
    Then the products catalog should load successfully despite latency
    When I add the product "Sauce Labs Backpack" to the cart
    And I open the cart
    Then the cart should contain the product "Sauce Labs Backpack"
