Feature: Menú
  Para poder moverme por la tienda y gestionar mi sesión
  Como comprador que ha iniciado sesión
  Quiero usar el menú en la parte superior de la página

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

  @smoke @navigation
  Scenario: CA01a - Abrir el menú
    When abro el menú
    Then debería ver estas opciones del menú:
      | opción          |
      | All Items       |
      | Dynamic Catalog |
      | About           |
      | Logout          |
      | Reset App State |

  @smoke @navigation
  Scenario: CA01b - Cerrar el menú
    Given tengo el menú abierto
    When cierro el menú
    Then no debería ver las opciones del menú

  @navigation
  Scenario: MENU-CA02 - "All Items" me lleva de vuelta a la página de productos
    Given estoy viendo el detalle de "Sauce Labs Backpack"
    When abro el menú
    And elijo la opción "All Items" en el menú
    Then debería ver la página de productos

  @navigation
  Scenario: MENU-CA03 - "About" me lleva al sitio web de Sauce Labs
    When abro el menú
    And elijo la opción "About" en el menú
    Then debería estar en el sitio web de Sauce Labs

  @smoke @state
  Scenario: CA04a - "Reset App State" quita la cantidad de productos del icono del carrito
    Given he agregado el producto "Sauce Labs Backpack" al carrito
    When abro el menú
    And elijo la opción "Reset App State" en el menú
    Then no debería ver ninguna cantidad de productos en el icono del carrito de compras

  @smoke @state
  Scenario: CA04b - "Reset App State" vacía el carrito
    Given he agregado el producto "Sauce Labs Backpack" al carrito
    And abro el menú
    And elijo la opción "Reset App State" en el menú
    When abro el carrito de compras
    Then el carrito debería estar vacío

  @smoke @security @session
  Scenario: CA05 - "Logout" vuelve a la página de inicio de sesión
    When abro el menú
    And elijo la opción "Logout" en el menú
    Then debería ver la página de inicio de sesión

  @security @session
  Scenario: MENU-CA05b - Después de cerrar sesión, el botón de retroceder no da acceso a la página de productos
    Given he cerrado sesión desde el menú
    When uso el botón de retroceder del navegador
    Then debería ver la página de inicio de sesión
    And no debería poder ver la lista de productos

  @security @session
  Scenario: CA05c - Después de cerrar sesión, el acceso directo a páginas privadas queda bloqueado
    Given he cerrado sesión desde el menú
    When intento abrir la página de productos directamente
    Then deberían llevarme de vuelta a la página de inicio de sesión
    And debería ver el mensaje de error "Epic sadface: You can only access '/inventory.html' when you are logged in."
    And no debería poder ver la lista de productos
