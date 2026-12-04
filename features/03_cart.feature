Feature: Carrito de compras
  Para poder revisar mi selección
  Como comprador que ha iniciado sesión
  Quiero agregar, quitar y conservar productos en mi carrito

  Background:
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

  Scenario: Quitar un producto del carrito
    Given he agregado el producto "Sauce Labs Backpack" al carrito
    And abro el carrito de compras
    When quito el producto "Sauce Labs Backpack" del carrito
    Then el carrito debería estar vacío
    And no debería ver ninguna cantidad de productos en el icono del carrito de compras

  @cart @independent
  Scenario: CA04 - Al eliminar todos los productos el carrito queda vacío y desaparece el contador
    Given he agregado el producto "Sauce Labs Backpack" al carrito
    And he agregado el producto "Sauce Labs Bike Light" al carrito
    And abro el carrito de compras
    When elimino todos los productos del carrito
    Then el carrito debería estar vacío
    And no debería ver ninguna cantidad de productos en el icono del carrito de compras

  Scenario: Seguir comprando mantiene los productos en el carrito
    Given he agregado el producto "Sauce Labs Backpack" al carrito
    And he agregado el producto "Sauce Labs Bike Light" al carrito
    And abro el carrito de compras
    When sigo comprando
    Then debería ver la página de productos
    And debería ver la cantidad "2" en el icono del carrito de compras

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

  @cart @independent
  Scenario: CA06 - El contador coincide con la cantidad real tras múltiples incorporaciones y eliminaciones
    Given he agregado el producto "Sauce Labs Backpack" al carrito
    And he agregado el producto "Sauce Labs Bike Light" al carrito
    And he agregado el producto "Sauce Labs Bolt T-Shirt" al carrito
    When quito el producto "Sauce Labs Bike Light" del catálogo
    And agrego el producto "Sauce Labs Onesie" al carrito
    And abro el carrito de compras
    And quito el producto "Sauce Labs Bolt T-Shirt" del carrito
    Then el contador del carrito debería coincidir con la cantidad real de 2 productos:
      | producto            |
      | Sauce Labs Backpack |
      | Sauce Labs Onesie   |

  @cart @independent
  Scenario: El carrito muestra la cantidad de cada producto
    Given he agregado el producto "Sauce Labs Backpack" al carrito
    And he agregado el producto "Sauce Labs Bike Light" al carrito
    When abro el carrito de compras
    Then cada producto del carrito debería tener cantidad "1"

  @edge-case @empty-state @independent
  Scenario: TC-11 - Un carrito vacío no permite completar un pedido
    Given tengo un carrito de compras vacío
    And abro el carrito de compras
    When intento iniciar el pago
    Then no debería ver el resumen del pedido
    And no puedo completar mi compra
