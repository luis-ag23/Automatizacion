Feature: Pago
  Para poder recibir mi pedido
  Como comprador que ha iniciado sesión
  Quiero completar la compra y ver la confirmación

  Background:
    Given estoy en la página de inicio de sesión
    And ingreso el usuario "standard_user" en el campo de usuario
    And ingreso la contraseña "secret_sauce" en el campo de contraseña
    And hago clic en el botón de iniciar sesión
    And estoy en la página de productos
    Then debería ver exactamente estos productos y precios en el catálogo:
      | producto                          | precio |
      | Sauce Labs Backpack               | $29.99 |
      | Sauce Labs Bike Light             | $9.99  |
      | Sauce Labs Bolt T-Shirt           | $15.99 |
      | Sauce Labs Fleece Jacket          | $49.99 |
      | Sauce Labs Onesie                 | $7.99  |
      | Test.allTheThings() T-Shirt (Red) | $15.99 |

  @smoke
  Scenario: Revisar el total del pedido antes de pagar
    Given he agregado el producto "Sauce Labs Backpack" al carrito
    And abro el carrito de compras
    And inicio el pago
    And completo mis datos de entrega con nombre "Luisa", apellido "Perez" y código postal "12345"
    When continúo al resumen del pedido
    Then el subtotal de los productos debería ser "$29.99"
    And el impuesto debería ser "$2.40"
    And el total debería ser "$32.39"

  @smoke
  Scenario: Completar la compra y ver la confirmación
    Given he agregado el producto "Sauce Labs Backpack" al carrito
    And abro el carrito de compras
    And inicio el pago
    And completo mis datos de entrega con nombre "Luisa", apellido "Perez" y código postal "12345"
    And continúo al resumen del pedido
    When confirmo mi pedido
    Then debería ver la confirmación "Thank you for your order!"

  Scenario: Cancelar el pago desde el resumen
    Given he agregado el producto "Sauce Labs Bike Light" al carrito
    And abro el carrito de compras
    And inicio el pago
    And completo mis datos de entrega con nombre "Luisa", apellido "Perez" y código postal "12345"
    And continúo al resumen del pedido
    When cancelo el pago
    Then debería ver la página de productos
    And debería ver la cantidad "1" en el icono del carrito de compras
    And el botón de "Sauce Labs Bike Light" en el catálogo debería mostrar "Remove"

  @navigation @checkout @independent
  Scenario: Cancelar el pago desde la página de información vuelve al carrito
    Given he agregado el producto "Sauce Labs Backpack" al carrito
    And voy a la página de información de pago
    When cancelo el pago
    Then debería ver la página del carrito
    And el carrito debería contener el producto "Sauce Labs Backpack"

  @resilience @session @independent
  Scenario: TC-03 - El resumen del pedido sigue ahí después de actualizar la página
    Given he agregado el producto "Sauce Labs Backpack" al carrito
    And voy a la página de información de pago
    And completo mis datos de entrega con nombre "Carlos", apellido "Santana" y código postal "28001"
    And continúo al resumen del pedido
    When actualizo la página
    Then debería seguir en la página de resumen del pedido
    And el carrito debería contener el producto "Sauce Labs Backpack"

  @validation @checkout @boundary @independent
  Scenario Outline: TC-04 - El pago me pide completar la información faltante
    Given he agregado el producto "Sauce Labs Onesie" al carrito
    And voy a la página de información de pago
    When completo mis datos de entrega con nombre "<nombre>", apellido "<apellido>" y código postal "<código postal>"
    And continúo al siguiente paso
    Then debería ver el mensaje de error "<error>"
    And debería permanecer en la página de información de pago
    And no debería ver el resumen del pedido

    Examples:
      | nombre  | apellido | código postal | error                          |
      | Ana     |          | 45000         | Error: Last Name is required   |
      | Roberto | Gomez    |               | Error: Postal Code is required |
      |         | Torres   | 28013         | Error: First Name is required  |

  @validation @checkout @data-integrity @independent
  Scenario: TC-06 - Se aceptan nombres con caracteres especiales y códigos postales internacionales
    Given he agregado el producto "Sauce Labs Bolt T-Shirt" al carrito
    And voy a la página de información de pago
    When completo mis datos de entrega con nombre "Jean-Luc", apellido "O'Connor & Smith" y código postal "SW1A 1AA-90210"
    And continúo al siguiente paso
    Then debería ver el resumen del pedido
    And debería ver el método de pago "SauceCard #31337"
    And el total debería ser "$17.27"

  @checkout @independent
  Scenario: El resumen del pedido muestra la información de envío
    Given he agregado el producto "Sauce Labs Backpack" al carrito
    And avanzo por el pago con datos de entrega válidos
    Then debería ver el resumen del pedido
    And debería ver la información de envío "Free Pony Express Delivery!"

  @business-rules @calculation @smoke @independent
  Scenario: TC-10 - El subtotal, el impuesto y el total final son correctos para varios productos
    Given he agregado los siguientes productos al carrito:
      | producto                | precio |
      | Sauce Labs Backpack     | 29.99  |
      | Sauce Labs Bike Light   | 9.99   |
      | Sauce Labs Bolt T-Shirt | 15.99  |
    And avanzo por el pago con datos de entrega válidos
    Then el subtotal de los productos debería ser "$55.97"
    And el impuesto debería ser "$4.48"
    And el total debería ser "$60.45"

  @navigation @post-checkout @independent
  Scenario: TC-12 - Después de completar un pedido puedo volver al catálogo
    Given he completado la compra de "Sauce Labs Onesie"
    When vuelvo a la lista de productos
    Then debería ver la página de productos
    And no debería ver ninguna cantidad de productos en el icono del carrito de compras
    And todos los botones del catálogo de productos deberían mostrar "Add to cart"

  @resilience @error-recovery @independent
  Scenario: TC-13a - El pago me indica qué información falta
    Given he agregado el producto "Sauce Labs Backpack" al carrito
    And voy a la página de información de pago
    When continúo al siguiente paso sin completar mis datos
    Then debería ver el mensaje de error "Error: First Name is required"
    And debería permanecer en la página de información de pago

  @resilience @error-recovery @independent
  Scenario: TC-13b - Puedo continuar después de corregir la información faltante
    Given he agregado el producto "Sauce Labs Backpack" al carrito
    And voy a la página de información de pago
    And continúo al siguiente paso sin completar mis datos
    When completo mis datos de entrega con nombre "Elena", apellido "Torres" y código postal "28013"
    And continúo al siguiente paso
    Then el mensaje de error ya no debería ser visible
    And debería ver el resumen del pedido
