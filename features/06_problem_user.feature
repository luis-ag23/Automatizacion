@integrity @visual-regression
Feature: Imágenes de los productos
  Para poder notar cuando una imagen de producto no se muestra correctamente
  Como comprador
  Quiero ver las imágenes de los productos tal como fueron diseñadas

  Background:
    Given estoy en la página de inicio de sesión
    When ingreso el usuario "problem_user" en el campo de usuario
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

  Scenario: TC-15 - Las imágenes de los productos no son las reales para el usuario con problemas
    When observo las imágenes de los productos
    Then estos productos deberían mostrar una imagen de reemplazo en su lugar:
      | producto                          |
      | Sauce Labs Backpack               |
      | Sauce Labs Bike Light             |
      | Sauce Labs Bolt T-Shirt           |
      | Sauce Labs Fleece Jacket          |
      | Sauce Labs Onesie                 |
      | Test.allTheThings() T-Shirt (Red) |

  @navigation @problem-user
  Scenario: PROBLEM-CA03 - El enlace About de problem_user redirige a la página de error 404
    When abro el menú
    And elijo la opción "About" en el menú
    Then debería ver la página de error 404 de Sauce Labs
