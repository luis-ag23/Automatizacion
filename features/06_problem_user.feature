@integrity @visual-regression
Feature: Imágenes de los productos
  Para poder notar cuando una imagen de producto no se muestra correctamente
  Como comprador
  Quiero ver las imágenes de los productos tal como fueron diseñadas

  Background:
    Given he iniciado sesión como "problem_user" con la contraseña "secret_sauce"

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
