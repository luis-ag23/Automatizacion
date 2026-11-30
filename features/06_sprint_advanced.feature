# language: es
@sprint @regression
Característica: Suite de Pruebas Avanzadas e Independientes para Swag Labs
  Como QA Automation Engineer
  Quiero validar la resiliencia, consistencia de negocio, casos límite y seguridad de la aplicación
  Para garantizar la estabilidad y calidad de la plataforma bajo condiciones no convencionales

  # ============================================================================
  # BLOQUE 1: SEGURIDAD, ACCESO NO AUTORIZADO Y GESTIÓN DE SESIÓN
  # ============================================================================

  @security @unauthenticated @independent
  Escenario: TC-01 - Bloqueo de acceso directo por URL a páginas internas sin sesión activa
    Dado que soy un usuario anónimo sin sesión activa
    Cuando intento navegar directamente a la URL de "/inventory.html"
    Entonces el sistema debe redirigirme a la página de login
    Y debe mostrar el mensaje de error "Epic sadface: You can only access '/inventory.html' when you are logged in."

  @security @session @navigation @independent
  Escenario: TC-02 - Prevención de acceso a vistas protegidas usando el botón atrás tras cerrar sesión
    Dado que inicio sesión con el usuario "standard_user" y contraseña "secret_sauce"
    Y me encuentro en la página de catálogo de productos
    Cuando abro el menú lateral y selecciono cerrar sesión
    Y navego hacia atrás usando el historial del navegador
    Entonces no debo tener acceso al catálogo de productos
    Y debo permanecer en la página de login con la sesión invalidada

  @resilience @session @independent
  Escenario: TC-03 - Persistencia del estado y datos del pedido al recargar el navegador en checkout
    Dado que inicio sesión con el usuario "standard_user" y contraseña "secret_sauce"
    Y agrego el producto "Sauce Labs Backpack" al carrito
    Y accedo a la pantalla de checkout
    Y lleno los datos de envio con nombre "Carlos", apellido "Santana" y código postal "28001"
    Y avanzo a la pantalla de resumen del pedido
    Cuando recargo la página actual del navegador
    Entonces debo permanecer en la pantalla de resumen del pedido
    Y el producto "Sauce Labs Backpack" debe seguir listado con su precio correspondiente

  # ============================================================================
  # BLOQUE 2: CASOS LÍMITE Y VALIDACIÓN DE FORMULARIOS (CHECKOUT)
  # ============================================================================

  @validation @checkout @boundary @independent
  Escenario: TC-04 - Validación de campo obligatorio faltante para el apellido en checkout
    Dado que inicio sesión con el usuario "standard_user" y contraseña "secret_sauce"
    Y agrego el producto "Sauce Labs Onesie" al carrito
    Y navego a la pantalla de checkout
    Cuando completo el formulario con nombre "Ana", apellido "" y código postal "45000"
    Y presiono el botón para continuar
    Entonces se debe mostrar el mensaje de error "Error: Last Name is required"

  @validation @checkout @boundary @independent
  Escenario: TC-05 - Validación de campo obligatorio faltante para el código postal en checkout
    Dado que inicio sesión con el usuario "standard_user" y contraseña "secret_sauce"
    Y agrego el producto "Sauce Labs Fleece Jacket" al carrito
    Y navego a la pantalla de checkout
    Cuando completo el formulario con nombre "Roberto", apellido "Gómez" y código postal ""
    Y presiono el botón para continuar
    Entonces se debe mostrar el mensaje de error "Error: Postal Code is required"

  @validation @checkout @data-integrity @independent
  Escenario: TC-06 - Aceptación y sanitización de caracteres especiales y códigos postales alfanuméricos internacionales
    Dado que inicio sesión con el usuario "standard_user" y contraseña "secret_sauce"
    Y agrego el producto "Sauce Labs Bolt T-Shirt" al carrito
    Y navego a la pantalla de checkout
    Cuando completo el formulario con nombre "Jean-Luc", apellido "O'Connor & Smith" y código postal "SW1A 1AA-90210"
    Y presiono el botón para continuar
    Entonces el sistema debe permitir el paso a la pantalla de resumen sin mostrar errores de validación
    Y el ítem total y opciones de pago deben mostrarse correctamente

  # ============================================================================
  # BLOQUE 3: CONSISTENCIA DE UI, ESTADO REACTIVO Y CATÁLOGO
  # ============================================================================

  @ui-consistency @catalog @independent
  Escenario: TC-07 - Sincronización bidireccional del botón de estado entre catálogo y vista de detalle
    Dado que inicio sesión con el usuario "standard_user" y contraseña "secret_sauce"
    Y me encuentro en el catálogo de productos
    Cuando abro el detalle del producto "Sauce Labs Bike Light"
    Y hago clic en "Add to cart" en la página de detalle
    Y regreso a la lista de productos
    Entonces el botón de "Sauce Labs Bike Light" en el catálogo debe cambiar a "Remove"
    Y el contador del carrito debe indicar "1"
    Cuando hago clic en "Remove" para "Sauce Labs Bike Light" desde el catálogo
    Entonces el botón debe alternar nuevamente a "Add to cart"
    Y el badge numérico del carrito no debe mostrarse

  @ui-consistency @sorting @independent
  Escenario: TC-08 - Integridad del contenido del carrito al aplicar ordenamiento inverso por precio
    Dado que inicio sesión con el usuario "standard_user" y contraseña "secret_sauce"
    Y agrego el producto "Sauce Labs Onesie" al carrito
    Y agrego el producto "Sauce Labs Fleece Jacket" al carrito
    Cuando ordeno los productos por "Price (high to low)"
    Entonces los productos en catálogo deben mostrarse ordenados descendentemente por precio
    Y el contador del carrito debe conservar exactamente "2" artículos seleccionados
    Y al ingresar al carrito deben figurar "Sauce Labs Onesie" y "Sauce Labs Fleece Jacket"

  @ui-consistency @sorting @independent
  Escenario: TC-09 - Ordenamiento alfabético inverso del catálogo (Z a A)
    Dado que inicio sesión con el usuario "standard_user" y contraseña "secret_sauce"
    Y me encuentro en el catálogo de productos
    Cuando ordeno los productos por "Name (Z to A)"
    Entonces el primer producto visible en la lista debe ser "Test.allTheThings() T-Shirt (Red)"
    Y el último producto visible en la lista debe ser "Sauce Labs Backpack"

  # ============================================================================
  # BLOQUE 4: REGLAS DE NEGOCIO, CÁLCULO DE TOTALES Y ESTADOS VACÍOS
  # ============================================================================

  @business-rules @calculation @smoke @independent
  Escenario: TC-10 - Consistencia matemática de subtotal, cálculo de impuestos y total final con múltiples productos
    Dado que inicio sesión con el usuario "standard_user" y contraseña "secret_sauce"
    Y agrego los siguientes productos al carrito:
      | producto                 | precio |
      | Sauce Labs Backpack      | 29.99  |
      | Sauce Labs Bike Light    | 9.99   |
      | Sauce Labs Bolt T-Shirt  | 15.99  |
    Y avanzo por el checkout con datos válidos de comprador
    Entonces el subtotal de los ítems debe ser exactamente "$55.97"
    Y el valor de impuesto aplicado (tax) debe ser "$4.48"
    Y el precio total a pagar debe ser exactamente "$60.45"

  @edge-case @empty-state @independent
  Escenario: TC-11 - Comportamiento del flujo de checkout iniciando desde un carrito vacío
    Dado que inicio sesión con el usuario "standard_user" y contraseña "secret_sauce"
    Y me aseguro de que el carrito de compras no tenga ningún producto
    Cuando ingreso directamente a la vista del carrito
    Entonces la lista de productos del carrito debe estar vacía
    Y si inicio el proceso de checkout el sistema no debe permitir procesar un cobro sin artículos

  @navigation @post-checkout @independent
  Escenario: TC-12 - Reinicio y disponibilidad del catálogo tras completar una orden (Back Home)
    Dado que inicio sesión con el usuario "standard_user" y contraseña "secret_sauce"
    Y realizo el flujo completo de compra de "Sauce Labs Onesie" hasta ver la pantalla de éxito
    Cuando hago clic en el botón "Back Home"
    Entonces debo ser redirigido al catálogo principal de productos
    Y el carrito debe encontrarse en estado inicial sin badge visible
    Y todos los botones de los productos deben estar disponibles con la etiqueta "Add to cart"

  # ============================================================================
  # BLOQUE 5: MANEJO DE ERRORES, RECUPERACIÓN Y USUARIOS ATÍPICOS
  # ============================================================================

  @resilience @error-recovery @independent
  Escenario: TC-13 - Recuperación de checkout tras corregir datos luego de un fallo de validación
    Dado que inicio sesión con el usuario "standard_user" y contraseña "secret_sauce"
    Y agrego el producto "Sauce Labs Backpack" al carrito
    Y accedo a la pantalla de checkout
    Cuando intento continuar con todos los campos del formulario vacíos
    Entonces debo visualizar el mensaje de error "Error: First Name is required"
    Cuando subsano el error ingresando nombre "Elena", apellido "Torres" y código "28013"
    Y presiono nuevamente el botón para continuar
    Entonces el mensaje de error debe desaparecer
    Y debo visualizar con éxito el resumen de la orden

  @performance @user-profile @independent
  Escenario: TC-14 - Resiliencia funcional ante latencia simulada con usuario de rendimiento degradado
    Dado que inicio sesión con el usuario "performance_glitch_user" y contraseña "secret_sauce"
    Entonces el catálogo de productos debe cargar exitosamente a pesar de la latencia
    Cuando agrego el producto "Sauce Labs Backpack" al carrito
    Y me dirijo al carrito de compras
    Entonces el producto "Sauce Labs Backpack" debe visualizarse de forma íntegra y sin pérdida de datos

  @integrity @visual-regression @independent
  Escenario: TC-15 - Comprobación de que el usuario problemático produce imágenes rotas en el catálogo
    Dado que inicio sesión con el usuario "problem_user" y contraseña "secret_sauce"
    Cuando inspecciono los recursos gráficos del catálogo de productos
    Entonces se debe detectar la presencia de imágenes genéricas o rotas (sl-404)
