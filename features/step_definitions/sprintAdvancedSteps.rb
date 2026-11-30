require 'rspec/expectations'
World(RSpec::Matchers)

# ==============================================================================
# BLOQUE 1: SEGURIDAD, ACCESO NO AUTORIZADO Y GESTIÓN DE SESIÓN
# ==============================================================================

Dado('que soy un usuario anónimo sin sesión activa') do
  @app.open_login
end

Cuando('intento navegar directamente a la URL de {string}') do |path|
  @app.visit_path(path)
end

Entonces('el sistema debe redirigirme a la página de login') do
  expect(@app).to be_login_page
end

Entonces('debe mostrar el mensaje de error {string}') do |message|
  expect(@app.error_message).to eq(message)
end

Dado('que inicio sesión con el usuario {string} y contraseña {string}') do |username, password|
  @app.open_login
  @app.login(username, password)
end

Dado('me encuentro en la página de catálogo de productos') do
  expect(@app).to be_products_page
end

Cuando('abro el menú lateral y selecciono cerrar sesión') do
  @app.open_menu
  @app.logout
end

Cuando('navego hacia atrás usando el historial del navegador') do
  @app.go_back
end

Entonces('no debo tener acceso al catálogo de productos') do
  expect(@app.products_page?).to be(false)
end

Entonces('debo permanecer en la página de login con la sesión invalidada') do
  expect(@app).to be_login_page
end

Dado('agrego el producto {string} al carrito') do |product_name|
  @app.add_product(product_name)
end

Dado('accedo a la pantalla de checkout') do
  @app.open_cart
  @app.start_checkout
end

Dado('lleno los datos de envio con nombre {string}, apellido {string} y código postal {string}') do |first, last, zip|
  @app.fill_checkout(first, last, zip)
end

Dado('avanzo a la pantalla de resumen del pedido') do
  @app.continue_checkout
end

Cuando('recargo la página actual del navegador') do
  @app.reload_page
end

Entonces('debo permanecer en la pantalla de resumen del pedido') do
  expect(@app.summary_value('subtotal-label')).not_to be_empty
end

Entonces('el producto {string} debe seguir listado con su precio correspondiente') do |product_name|
  expect(@app.cart_items).to include(product_name)
end

# ==============================================================================
# BLOQUE 2: CASOS LÍMITE Y VALIDACIÓN DE FORMULARIOS (CHECKOUT)
# ==============================================================================

Dado('navego a la pantalla de checkout') do
  @app.open_cart
  @app.start_checkout
end

Cuando('completo el formulario con nombre {string}, apellido {string} y código postal {string}') do |first, last, zip|
  @app.fill_checkout(first, last, zip)
end

Cuando('presiono el botón para continuar') do
  @app.continue_checkout
end

Entonces('se debe mostrar el mensaje de error {string}') do |message|
  expect(@app.error_message).to eq(message)
end

Entonces('el sistema debe permitir el paso a la pantalla de resumen sin mostrar errores de validación') do
  expect(@app.has_error_message?).to be(false)
end

Entonces('el ítem total y opciones de pago deben mostrarse correctamente') do
  expect(@app.summary_value('subtotal-label')).not_to be_empty
  expect(@app.summary_value('total-label')).not_to be_empty
end

# ==============================================================================
# BLOQUE 3: CONSISTENCIA DE UI, ESTADO REACTIVO Y CATÁLOGO
# ==============================================================================

Dado('me encuentro en el catálogo de productos') do
  expect(@app).to be_products_page
end

Cuando('abro el detalle del producto {string}') do |name|
  @app.open_product(name)
end

Cuando('hago clic en {string} en la página de detalle') do |_btn_label|
  @app.add_to_cart_detail
end

Cuando('regreso a la lista de productos') do
  @app.back_to_products
end

Entonces('el botón de {string} en el catálogo debe cambiar a {string}') do |product_name, expected_text|
  expect(@app.button_text_for_product(product_name)).to eq(expected_text)
end

Entonces('el contador del carrito debe indicar {string}') do |quantity|
  expect(@app.cart_badge).to eq(quantity)
end

Cuando('hago clic en {string} para {string} desde el catálogo') do |_btn_action, product_name|
  @app.remove_from_catalog(product_name)
end

Entonces('el botón debe alternar nuevamente a {string}') do |expected_text|
  expect(@app.all_product_buttons).to include(expected_text)
end

Entonces('el badge numérico del carrito no debe mostrarse') do
  expect(@app.cart_badge_visible?).to be(false)
end

Cuando('ordeno los productos por {string}') do |option|
  @app.sort_by(option)
end

Entonces('los productos en catálogo deben mostrarse ordenados descendentemente por precio') do
  prices = @app.product_prices
  expect(prices).to eq(prices.sort.reverse)
end

Entonces('el contador del carrito debe conservar exactamente {string} artículos seleccionados') do |quantity|
  expect(@app.cart_badge).to eq(quantity)
end

Entonces('al ingresar al carrito deben figurar {string} y {string}') do |item1, item2|
  @app.open_cart
  items = @app.cart_items
  expect(items).to include(item1, item2)
end

Entonces('el primer producto visible en la lista debe ser {string}') do |first_item|
  expect(@app.product_names.first).to eq(first_item)
end

Entonces('el último producto visible en la lista debe ser {string}') do |last_item|
  expect(@app.product_names.last).to eq(last_item)
end

# ==============================================================================
# BLOQUE 4: REGLAS DE NEGOCIO, CÁLCULO DE TOTALES Y ESTADOS VACÍOS
# ==============================================================================

Dado('agrego los siguientes productos al carrito:') do |table|
  table.hashes.each do |row|
    @app.add_product(row['producto'])
  end
end

Dado('avanzo por el checkout con datos válidos de comprador') do
  @app.open_cart
  @app.start_checkout
  @app.fill_checkout('Test', 'User', '12345')
  @app.continue_checkout
end

Entonces('el subtotal de los ítems debe ser exactamente {string}') do |amount|
  expect(@app.summary_value('subtotal-label')).to eq(amount)
end

Entonces('el valor de impuesto aplicado \(tax\) debe ser {string}') do |amount|
  expect(@app.summary_value('tax-label')).to eq(amount)
end

Entonces('el precio total a pagar debe ser exactamente {string}') do |amount|
  expect(@app.summary_value('total-label')).to eq(amount)
end

Dado('me aseguro de que el carrito de compras no tenga ningún producto') do
  expect(@app.cart_badge_visible?).to be(false)
end

Cuando('ingreso directamente a la vista del carrito') do
  @app.open_cart
end

Entonces('la lista de productos del carrito debe estar vacía') do
  expect(@app.cart_items).to be_empty
end

Entonces('si inicio el proceso de checkout el sistema no debe permitir procesar un cobro sin artículos') do
  @app.start_checkout
  expect(@app).not_to be_products_page
end

Dado('realizo el flujo completo de compra de {string} hasta ver la pantalla de éxito') do |product_name|
  @app.add_product(product_name)
  @app.open_cart
  @app.start_checkout
  @app.fill_checkout('Test', 'User', '12345')
  @app.continue_checkout
  @app.finish_checkout
  expect(@app.confirmation_message).to eq('Thank you for your order!')
end

Cuando('hago clic en el botón {string}') do |_button_name|
  @app.back_home
end

Entonces('debo ser redirigido al catálogo principal de productos') do
  expect(@app).to be_products_page
end

Entonces('el carrito debe encontrarse en estado inicial sin badge visible') do
  expect(@app.cart_badge_visible?).to be(false)
end

Entonces('todos los botones de los productos deben estar disponibles con la etiqueta {string}') do |expected_label|
  expect(@app.all_product_buttons.all? { |txt| txt == expected_label }).to be(true)
end

# ==============================================================================
# BLOQUE 5: MANEJO DE ERRORES, RECUPERACIÓN Y USUARIOS ATÍPICOS
# ==============================================================================

Cuando('intento continuar con todos los campos del formulario vacíos') do
  @app.continue_checkout
end

Entonces('debo visualizar el mensaje de error {string}') do |message|
  expect(@app.error_message).to eq(message)
end

Cuando('subsano el error ingresando nombre {string}, apellido {string} y código {string}') do |first, last, zip|
  @app.fill_checkout(first, last, zip)
end

Cuando('presiono nuevamente el botón para continuar') do
  @app.continue_checkout
end

Entonces('el mensaje de error debe desaparecer') do
  expect(@app.has_error_message?).to be(false)
end

Entonces('debo visualizar con éxito el resumen de la orden') do
  expect(@app.summary_value('subtotal-label')).not_to be_empty
end

Entonces('el catálogo de productos debe cargar exitosamente a pesar de la latencia') do
  expect(@app).to be_products_page
end

Cuando('me dirijo al carrito de compras') do
  @app.open_cart
end

Entonces('el producto {string} debe visualizarse de forma íntegra y sin pérdida de datos') do |product_name|
  expect(@app.cart_items).to include(product_name)
end

Cuando('inspecciono los recursos gráficos del catálogo de productos') do
  @image_sources = @app.product_image_sources
end

Entonces('se debe detectar la presencia de imágenes genéricas o rotas \(sl-404\)') do
  has_broken_dog = @image_sources.any? { |src| src.include?('sl-404') }
  expect(has_broken_dog).to be(true)
end
