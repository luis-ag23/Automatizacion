@integrity @visual-regression
Feature: Imágenes de los productos
  Para poder notar cuando una imagen de producto no se muestra correctamente
  Como comprador
  Quiero ver las imágenes de los productos tal como fueron diseñadas

  Scenario: TC-15 - Las imágenes de los productos no son las reales para el usuario con problemas
    Given estoy en la página de inicio de sesión
    And ingreso el usuario "problem_user" en el campo de usuario
    And ingreso la contraseña "secret_sauce" en el campo de contraseña
    And hago clic en el botón de iniciar sesión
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

  @navigation @problem-user
  Scenario: CA03 - El enlace About de problem_user redirige a la página de error 404
    Given estoy en la página de inicio de sesión
    And ingreso el usuario "problem_user" en el campo de usuario
    And ingreso la contraseña "secret_sauce" en el campo de contraseña
    And hago clic en el botón de iniciar sesión
    And estoy en la página de productos
    When abro el menú
    And elijo la opción "About" en el menú
    Then debería ser redirigido a la página 404 de Sauce Labs
