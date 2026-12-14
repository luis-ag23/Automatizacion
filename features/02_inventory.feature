Feature: Catálogo de productos
  Para poder elegir qué comprar
  Como comprador que ha iniciado sesión
  Quiero ver los productos y elegir los que me gustan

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

  Scenario: El catálogo muestra los seis productos
    Then debería ver exactamente estos productos y precios en el catálogo:
      | producto                          | precio |
      | Sauce Labs Backpack               | $29.99 |
      | Sauce Labs Bike Light             | $9.99  |
      | Sauce Labs Bolt T-Shirt           | $15.99 |
      | Sauce Labs Fleece Jacket          | $49.99 |
      | Sauce Labs Onesie                 | $7.99  |
      | Test.allTheThings() T-Shirt (Red) | $15.99 |

  Scenario: Agregar un producto al carrito desde el catálogo
    When agrego el producto "Sauce Labs Backpack" al carrito
    Then debería ver la cantidad "1" en el icono del carrito de compras
    And el botón de "Sauce Labs Backpack" en el catálogo debería mostrar "Remove"

  Scenario Outline: Ordenar el catálogo
    Given el catálogo está ordenado por "<orden inicial>"
    When ordeno los productos por "<opción>"
    Then la opción de orden seleccionada debería seguir siendo "<opción>"
    And los productos deberían estar ordenados por "<orden>"

    Examples:
      | orden inicial | opción              | orden                   |
      | Name (Z to A) | Name (A to Z)       | nombre de A a Z         |
      | Name (A to Z) | Name (Z to A)       | nombre de Z a A         |
      | Name (A to Z) | Price (low to high) | precio de menor a mayor |
      | Name (A to Z) | Price (high to low) | precio de mayor a menor |

  Scenario: Ver el detalle de un producto
    When abro el detalle de "Sauce Labs Backpack"
    Then debería ver la página de detalle de "Sauce Labs Backpack"

  @catalog @independent
  Scenario: La página de detalle muestra el precio del producto
    When abro el detalle de "Sauce Labs Backpack"
    Then debería ver la página de detalle de "Sauce Labs Backpack"
    And el precio del producto en la página de detalle debería ser "$29.99"

  Scenario: Volver a la lista de productos desde el detalle de un producto
    Given estoy viendo el detalle de "Sauce Labs Backpack"
    When vuelvo a la lista de productos
    Then debería ver la página de productos

  @ui-consistency @catalog @independent
  Scenario: TC-07a - Agregar un producto desde su página de detalle actualiza el catálogo
    When abro el detalle de "Sauce Labs Bike Light"
    And agrego el producto desde la página de detalle
    And vuelvo a la lista de productos
    Then el botón de "Sauce Labs Bike Light" en el catálogo debería mostrar "Remove"
    And debería ver la cantidad "1" en el icono del carrito de compras

  @ui-consistency @catalog @independent
  Scenario: Quitar un producto desde su página de detalle actualiza el carrito
    Given he agregado el producto "Sauce Labs Backpack" al carrito
    And abro el detalle de "Sauce Labs Backpack"
    When quito el producto desde la página de detalle
    Then el botón de la página de detalle debería mostrar "Add to cart"
    And no debería ver ninguna cantidad de productos en el icono del carrito de compras

  @ui-consistency @catalog @independent
  Scenario: TC-07b - Quitar un producto del catálogo actualiza su botón
    Given he agregado el producto "Sauce Labs Bike Light" al carrito
    When quito el producto "Sauce Labs Bike Light" del catálogo
    Then el botón de "Sauce Labs Bike Light" en el catálogo debería mostrar "Add to cart"
    And no debería ver ninguna cantidad de productos en el icono del carrito de compras

  @ui-consistency @sorting @independent
  Scenario: TC-08a - Ordenar el catálogo por precio descendente mantiene la cantidad del carrito
    Given he agregado el producto "Sauce Labs Onesie" al carrito
    And he agregado el producto "Sauce Labs Fleece Jacket" al carrito
    When ordeno los productos por "Price (high to low)"
    Then los productos del catálogo deberían estar ordenados por precio de mayor a menor
    And debería ver la cantidad "2" en el icono del carrito de compras

  @ui-consistency @sorting @independent
  Scenario: TC-08b - Ordenar el catálogo no cambia los productos del carrito
    Given he agregado el producto "Sauce Labs Onesie" al carrito
    And he agregado el producto "Sauce Labs Fleece Jacket" al carrito
    And ordeno los productos por "Price (high to low)"
    When abro el carrito de compras
    Then el carrito debería contener "Sauce Labs Onesie" y "Sauce Labs Fleece Jacket"

  @ui-consistency @sorting @independent
  Scenario: TC-09 - Ordenamiento alfabético inverso del catálogo (Z a A)
    When ordeno los productos por "Name (Z to A)"
    Then la opción de orden seleccionada debería seguir siendo "Name (Z to A)"
    And los productos deberían estar ordenados por "nombre de Z a A"

  @ui-consistency @sorting @independent
  Scenario: INV-CA06 - Agregar un producto al carrito actualiza el contador y conserva el orden seleccionado
    When ordeno los productos por "Price (low to high)"
    And agrego el producto "Sauce Labs Onesie" al carrito
    Then debería ver la cantidad "1" en el icono del carrito de compras
    And la opción de orden seleccionada debería seguir siendo "Price (low to high)"
    And los productos deberían estar ordenados por "precio de menor a mayor"
