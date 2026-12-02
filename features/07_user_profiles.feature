@user-profiles @independent
Feature: Perfiles de usuario y comportamientos de cuenta
  Para verificar cómo se comporta cada cuenta de SauceDemo
  Como QA Automation Engineer
  Quiero validar el comportamiento esperado, errores, latencia y aislamiento para cada perfil de usuario

  @smoke @e2e
  Scenario: CA01 - standard_user puede completar una compra y cerrar sesión correctamente
    Given estoy en la página de inicio de sesión
    And inicio sesión con el usuario "standard_user" y la contraseña "secret_sauce"
    And estoy en la página de productos
    When agrego el producto "Sauce Labs Backpack" al carrito
    And completo el pago con datos de entrega válidos
    Then debería ver la confirmación "Thank you for your order!"
    When abro el menú
    And elijo la opción "Logout" en el menú
    Then debería ver la página de inicio de sesión
    And no debería poder ver la lista de productos

  @security
  Scenario: CA02 - Un intento fallido con locked_out_user no impide que standard_user inicie sesión después
    Given estoy en la página de inicio de sesión
    When inicio sesión con el usuario "locked_out_user" y la contraseña "secret_sauce"
    Then debería ver el mensaje de error "Epic sadface: Sorry, this user has been locked out."
    And debería permanecer en la página de inicio de sesión
    When inicio sesión con el usuario "standard_user" y la contraseña "secret_sauce"
    Then debería ver la página de productos

  @problem-user @visual-regression
  Scenario: CA03 - problem_user muestra imágenes de reemplazo en el catálogo y apunta About a la página 404
    Given estoy en la página de inicio de sesión
    And inicio sesión con el usuario "problem_user" y la contraseña "secret_sauce"
    And estoy en la página de productos
    When observo las imágenes de los productos
    Then estos productos deberían mostrar una imagen de reemplazo en su lugar:
      | producto                          |
      | Sauce Labs Backpack               |
      | Sauce Labs Bike Light             |
      | Sauce Labs Bolt T-Shirt           |
      | Sauce Labs Fleece Jacket          |
      | Sauce Labs Onesie                 |
      | Test.allTheThings() T-Shirt (Red) |
    When abro el menú
    Then el enlace About del menú debería apuntar a la página 404 de Sauce Labs

  @performance
  Scenario: CA04 - performance_glitch_user presenta la demora prevista del catálogo y las operaciones del carrito siguen disponibles
    Given estoy en la página de inicio de sesión
    When mido el tiempo de inicio de sesión de "performance_glitch_user" con la contraseña "secret_sauce"
    Then la carga del catálogo debería tardar al menos 4 segundos
    And debería ver la página de productos
    When agrego el producto "Sauce Labs Backpack" al carrito
    Then debería ver la cantidad "1" en el icono del carrito de compras
    When abro el carrito de compras
    Then debería ver el producto "Sauce Labs Backpack" en el carrito
    When quito el producto "Sauce Labs Backpack" del carrito
    Then el carrito debería estar vacío
    And no debería ver ninguna cantidad de productos en el icono del carrito de compras

  @error-user
  Scenario: CA05 - error_user genera errores al agregar determinados productos y al utilizar el ordenamiento
    Given estoy en la página de inicio de sesión
    And inicio sesión con el usuario "error_user" y la contraseña "secret_sauce"
    And estoy en la página de productos
    When intento agregar estos productos restringidos al carrito:
      | producto                          |
      | Sauce Labs Bolt T-Shirt           |
      | Sauce Labs Fleece Jacket          |
      | Test.allTheThings() T-Shirt (Red) |
    Then esos productos restringidos deberían permanecer sin agregarse con el botón "Add to cart"
    When intento ordenar el catálogo por "Name (Z to A)"
    Then debería mostrarse la alerta de error de ordenamiento "Sorting is broken! This error has been reported to Backtrace."
    And el orden del catálogo debería mantenerse sin cambios con "Sauce Labs Backpack" primero

  @visual-user @visual-regression
  Scenario: CA06 - visual_user muestra diferencias visuales y los importes del carrito y checkout son consistentes frente al catálogo
    Given estoy en la página de inicio de sesión
    And inicio sesión con el usuario "visual_user" y la contraseña "secret_sauce"
    And estoy en la página de productos
    When inspecciono el diseño visual y los precios del catálogo
    Then deberían existir anomalías visuales en el catálogo y en el icono del carrito
    And los precios del catálogo deberían diferir de los precios estándar
    When agrego los productos "Sauce Labs Backpack" y "Sauce Labs Bike Light" al carrito
    And abro el carrito de compras
    Then los precios de los productos en el carrito deberían coincidir con los importes y el subtotal del resumen de pago

  @isolation @session
  Scenario: CA07 - Los escenarios de cada perfil de usuario son independientes y no comparten una sesión activa
    Given estoy en la página de inicio de sesión
    When intento abrir la página de productos directamente
    Then deberían llevarme de vuelta a la página de inicio de sesión
    And debería ver el mensaje de error "Epic sadface: You can only access '/inventory.html' when you are logged in."
    When inicio sesión con el usuario "standard_user" y la contraseña "secret_sauce"
    Then debería ver la página de productos
    And no debería ver ninguna cantidad de productos en el icono del carrito de compras
