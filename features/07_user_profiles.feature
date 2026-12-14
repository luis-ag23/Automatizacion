@user-profiles @independent
Feature: Comportamiento de los distintos compradores
  Para comprobar que cada tipo de comprador recibe el comportamiento esperado
  Como comprador de SauceDemo
  Quiero que la tienda funcione correctamente para cada tipo de comprador

  Background:
    Given estoy en la página de inicio de sesión

  @smoke @e2e
  Scenario: CA01 - Un comprador estándar puede completar una compra
    Given he iniciado sesión como "standard_user" con la contraseña "secret_sauce"
    And he agregado el producto "Sauce Labs Backpack" al carrito
    When completo el pago con datos de entrega válidos
    Then debería ver la confirmación "Thank you for your order!"

  @security
  Scenario: PROFILE-CA02 - Un intento fallido con una cuenta bloqueada no impide iniciar sesión con una cuenta válida
    Given he intentado iniciar sesión con el usuario "locked_out_user" y la contraseña "secret_sauce"
    Then debería ver el mensaje de error "Epic sadface: Sorry, this user has been locked out."
    And debería permanecer en la página de inicio de sesión
    When inicio sesión con el usuario "standard_user" y la contraseña "secret_sauce"
    Then debería ver la página de productos
    And debería ver exactamente estos productos y precios en el catálogo:
      | producto                          | precio |
      | Sauce Labs Backpack               | $29.99 |
      | Sauce Labs Bike Light             | $9.99  |
      | Sauce Labs Bolt T-Shirt           | $15.99 |
      | Sauce Labs Fleece Jacket          | $49.99 |
      | Sauce Labs Onesie                 | $7.99  |
      | Test.allTheThings() T-Shirt (Red) | $15.99 |

  @performance
  Scenario: PROFILE-CA04 - Un comprador con una cuenta lenta puede iniciar sesión y usar el carrito
    Given he iniciado sesión como "performance_glitch_user" con la contraseña "secret_sauce"
    When agrego el producto "Sauce Labs Backpack" al carrito
    Then debería ver la cantidad "1" en el icono del carrito de compras

  @error-user
  Scenario: CA05a - El usuario con errores no puede agregar ciertos productos
    Given he iniciado sesión como "error_user" con la contraseña "secret_sauce"
    When intento agregar estos productos restringidos al carrito:
      | producto                          |
      | Sauce Labs Bolt T-Shirt           |
      | Sauce Labs Fleece Jacket          |
      | Test.allTheThings() T-Shirt (Red) |
    Then esos productos restringidos deberían permanecer sin agregarse con el botón "Add to cart"
    And no debería ver ninguna cantidad de productos en el icono del carrito de compras

  @error-user
  Scenario: PROFILE-CA05b - El usuario con errores ve un aviso al ordenar el catálogo
    Given he iniciado sesión como "error_user" con la contraseña "secret_sauce"
    When intento ordenar el catálogo por "Name (Z to A)"
    Then debería mostrarse la alerta de error de ordenamiento "Sorting is broken! This error has been reported to Backtrace."
    And el orden del catálogo debería mantenerse sin cambios con "Sauce Labs Backpack" primero

  @visual-user @visual-regression
  Scenario: CA06a - El usuario visual ve diferencias en el catálogo
    Given he iniciado sesión como "visual_user" con la contraseña "secret_sauce"
    When inspecciono el diseño visual del catálogo y del carrito
    Then deberían existir anomalías visuales en el catálogo y en el icono del carrito

  @visual-user @visual-regression
  Scenario: CA06b - Los precios del carrito y del resumen coinciden para el usuario visual
    Given he iniciado sesión como "visual_user" con la contraseña "secret_sauce"
    And he revisado los precios del catálogo
    And he agregado los productos "Sauce Labs Backpack" y "Sauce Labs Bike Light" al carrito
    When abro el resumen del pago
    Then los precios del carrito y del resumen deberían coincidir con los precios reales y con el subtotal

  @isolation @session
  Scenario: CA07 - Después de un intento sin sesión, un comprador válido puede iniciar sesión con el carrito vacío
    Given he intentado abrir la página de productos sin iniciar sesión
    When inicio sesión con el usuario "standard_user" y la contraseña "secret_sauce"
    Then debería ver la página de productos
    And no debería ver ninguna cantidad de productos en el icono del carrito de compras
