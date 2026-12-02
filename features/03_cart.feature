Feature: Carrito de compras
  Para poder revisar mi selección
  Como comprador que ha iniciado sesión
  Quiero agregar, quitar y conservar productos en mi carrito

  Background:
    Given estoy en la página de inicio de sesión
    And ingreso el usuario "standard_user" en el campo de usuario
    And ingreso la contraseña "secret_sauce" en el campo de contraseña
    And hago clic en el botón de iniciar sesión
    And estoy en la página de productos

  Scenario: Quitar un producto del carrito
    Given he agregado el producto "Sauce Labs Backpack" al carrito
    And abro el carrito de compras
    When quito el producto "Sauce Labs Backpack" del carrito
    Then el carrito debería estar vacío
    And no debería ver ninguna cantidad de productos en el icono del carrito de compras

  Scenario: Seguir comprando mantiene los productos en el carrito
    Given he agregado el producto "Sauce Labs Backpack" al carrito
    And he agregado el producto "Sauce Labs Bike Light" al carrito
    And abro el carrito de compras
    When sigo comprando
    Then debería ver la cantidad "2" en el icono del carrito de compras

  Scenario: El carrito conserva mis productos cuando vuelvo
    Given he agregado el producto "Sauce Labs Backpack" al carrito
    And he agregado el producto "Sauce Labs Bike Light" al carrito
    And abro el carrito de compras
    And sigo comprando
    When abro el carrito de compras
    Then el carrito debería contener exactamente estos productos:
      | producto              |
      | Sauce Labs Backpack   |
      | Sauce Labs Bike Light |

  @edge-case @empty-state @independent
  Scenario: TC-11 - Un carrito vacío no permite completar un pedido
    Given tengo un carrito de compras vacío
    And abro el carrito de compras
    When intento iniciar el pago
    Then no debería ver el resumen del pedido
    And no puedo completar mi compra
