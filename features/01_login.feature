Feature: Inicio de sesión
  Para poder comprar productos en línea
  Como comprador de Swag Labs
  Quiero iniciar sesión con mis credenciales

  @smoke
  Scenario: Inicio de sesión exitoso con un usuario estándar
    Given estoy en la página de inicio de sesión
    When ingreso el usuario "standard_user" en el campo de usuario
    And ingreso la contraseña "secret_sauce" en el campo de contraseña
    And hago clic en el botón de iniciar sesión
    Then debería ver la página de productos
    And debería ver exactamente estos productos y precios en el catálogo:
      | producto                          | precio |
      | Sauce Labs Backpack               | $29.99 |
      | Sauce Labs Bike Light             | $9.99  |
      | Sauce Labs Bolt T-Shirt           | $15.99 |
      | Sauce Labs Fleece Jacket          | $49.99 |
      | Sauce Labs Onesie                 | $7.99  |
      | Test.allTheThings() T-Shirt (Red) | $15.99 |
    And no debería ver ninguna cantidad de productos en el icono del carrito de compras

  @validation
  Scenario Outline: El inicio de sesión muestra un mensaje claro cuando los datos no son válidos
    Given estoy en la página de inicio de sesión
    When inicio sesión con el usuario "<usuario>" y la contraseña "<contraseña>"
    Then debería ver el mensaje de error "<error>"
    And debería permanecer en la página de inicio de sesión
    And no debería poder entrar a la tienda

    Examples:
      | usuario         | contraseña     | error                                                                     |
      | locked_out_user | secret_sauce   | Epic sadface: Sorry, this user has been locked out.                       |
      | standard_user   | wrong_password | Epic sadface: Username and password do not match any user in this service |
      |                 | secret_sauce   | Epic sadface: Username is required                                        |
      | standard_user   |                | Epic sadface: Password is required                                        |

  @validation
  Scenario: LOGIN-CA06 - El mensaje de error de inicio de sesión puede cerrarse
    Given estoy en la página de inicio de sesión
    When inicio sesión con el usuario "standard_user" y la contraseña "wrong_password"
    And cierro el mensaje de error de inicio de sesión
    Then el mensaje de error de inicio de sesión ya no debería ser visible
    And debería permanecer en la página de inicio de sesión

  @security @unauthenticated @independent
  Scenario: TC-01 - Un visitante que no ha iniciado sesión no puede abrir la página de productos directamente
    Given soy un visitante que no ha iniciado sesión
    When intento abrir la página de productos directamente
    Then deberían llevarme de vuelta a la página de inicio de sesión
    And debería ver el mensaje de error "Epic sadface: You can only access '/inventory.html' when you are logged in."
    And no debería poder ver la lista de productos

  @performance @user-profile @independent
  Scenario: TC-14 - Un comprador con una cuenta lenta puede ver la página de productos
    Given estoy en la página de inicio de sesión
    When ingreso el usuario "performance_glitch_user" en el campo de usuario
    And ingreso la contraseña "secret_sauce" en el campo de contraseña
    And hago clic en el botón de iniciar sesión
    Then debería ver la página de productos
    And debería ver exactamente estos productos y precios en el catálogo:
      | producto                          | precio |
      | Sauce Labs Backpack               | $29.99 |
      | Sauce Labs Bike Light             | $9.99  |
      | Sauce Labs Bolt T-Shirt           | $15.99 |
      | Sauce Labs Fleece Jacket          | $49.99 |
      | Sauce Labs Onesie                 | $7.99  |
      | Test.allTheThings() T-Shirt (Red) | $15.99 |

  @performance @user-profile @independent
  Scenario: TC-14b - Un comprador con una cuenta lenta puede agregar un producto al carrito
    Given estoy en la página de inicio de sesión
    And ingreso el usuario "performance_glitch_user" en el campo de usuario
    And ingreso la contraseña "secret_sauce" en el campo de contraseña
    And hago clic en el botón de iniciar sesión
    And estoy en la página de productos
    When agrego el producto "Sauce Labs Backpack" al carrito
    And abro el carrito de compras
    Then debería ver el producto "Sauce Labs Backpack" en el carrito
    And debería ver la cantidad "1" en el icono del carrito de compras
