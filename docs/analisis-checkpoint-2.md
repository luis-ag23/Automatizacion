# Análisis técnico del checkpoint 2 — SauceDemo

**Rama:** `mejoras/checkpoint-3`  
**Fecha:** 2026-12-10  
**Alcance:** desarrollo técnico y comentarios a los `.feature`. No incluye las observaciones de la demo (explicaciones, conclusiones o recomendaciones de la presentación).

## 0. Resumen ejecutivo

El proyecto tiene una base técnica buena: está organizado por features, usa Cucumber/Capybara/Selenium/RSpec, tiene Page Object, hooks, `Scenario Outline`, tablas, CI con GitHub Actions y un README detallado. El `dry-run` confirma **65 escenarios y 607 pasos, sin pasos indefinidos ni ambiguos**.

Las debilidades principales no están en la infraestructura, sino en:

1. **Backgrounds que no son solo precondiciones** y que repiten la validación del catálogo en todos los features.
2. **Pasos genéricos** que no describen el comportamiento observable del usuario.
3. **Validaciones que pueden dar falsos positivos**, especialmente el ordenamiento y TC-11.
4. **Lógica de test que oculta fallos**: reintentos de login, `sleep`, clics por JavaScript y recuperación visitando `/inventory.html` directamente.
5. **Evidencia de CI incompleta**: los screenshots de fallos no se suben como artifact.
6. **Trazabilidad ambigua**: IDs de escenario repetidos entre features y features con alcances mezclados.

La devolución “Validaciones Rigorosas: Parcial” y “G-W-T: Parcialmente” está justificada.

---

## 1. Separación: observaciones del docente vs. recomendaciones propias

| Tema | Origen | Evidencia | Acción |
|---|---|---|---|
| Backgrounds con `When`/`Then` y acciones | Observación del docente | `04_checkout.feature:6-19`, `05_menu.feature:6-19`; también 02, 03, 06 y 07 | Dejar en Background solo precondiciones (`Given`) |
| Pasos genéricos: “ver la página de productos”, “observo la lista” | Observación del docente | `02_inventory.feature:11,22`; `inventorySteps.rb:5-8` | Afirmar qué ve el usuario, no solo que “está en una página” |
| “inicio el pago” no dice cómo | Observación del docente | `04_checkout.feature:25`; `checkoutSteps.rb:3-5` | “presiono el botón Checkout” o similar |
| “página 404” ambigua | Observación del docente | `06_problem_user.feature:37`; `problemUserSteps.rb:16-18` | Validar URL **y** contenido visible de error |
| El ordenamiento no demuestra el orden esperado | Observación del docente | `02_inventory.feature:37-46`; `inventorySteps.rb:48-65` | Comparar contra un orden esperado explícito |
| Validaciones rigurosas parciales | Observación del docente | TC-11, detalle, “no ver resumen”, 404 | Reforzar aserciones débiles |
| Catálogo repetido en todos los Backgrounds | Recomendación propia | 02, 03, 04, 05 y 06 repiten la misma tabla de 6 productos | Quitarlo de donde no es el foco |
| El caso “Name (A to Z)” puede pasar sin ordenar | Recomendación propia | `02_inventory.feature:37-46` | Ordenar primero Z-A y luego A-Z, y verificar la opción seleccionada |
| TC-11 puede pasar sin probar el checkout | Recomendación propia | `03_cart.feature:77-83`; `cartSteps.rb:49-59` | Afirmar el resultado real del flujo vacío |
| Reintentos, `sleep` y visitas directas a `/inventory.html` | Recomendación propia | `saucedemoPage.rb:96-186` | Eliminar lógica que puede ocultar fallos |
| POM monolítico y con lógica de test adentro | Recomendación propia | `saucedemoPage.rb:1-590` | Dividir en páginas/componentes |
| CI no guarda screenshots de fallos | Recomendación propia | `.github/workflows/cucumber.yml` | Subir `reports/` completo, no solo el HTML |
| IDs de escenario duplicados | Recomendación propia | CA02, CA03, CA04, CA05b y CA06 aparecen en varios features | IDs únicos o tags de trazabilidad |
| Datos y valores hardcodeados | Recomendación propia | `Array.new(6)`, precios con `float`, columna `precio` sin usar | Fuente única de datos |
| README y entorno desalineados | Recomendación propia | README dice objetivo 45; el checkpoint habla de 65; Ruby local 3.0.2 vs CI 3.3 | Unificar cifras y versiones |

---

## 2. Observaciones del docente que están bien fundadas

### 2.1. Los Backgrounds no son solo precondiciones

El docente lo marcó en `04_checkout.feature` y `05_menu.feature`, pero el patrón se repite en casi todos:

```gherkin
Background:
  Given estoy en la página de inicio de sesión
  When ingreso el usuario "standard_user" ...
  And ingreso la contraseña ...
  And hago clic en el botón de iniciar sesión
  Then debería ver la página de productos
  And debería ver exactamente estos productos y precios en el catálogo:
    | producto | precio |
```

Problemas:

1. **Rompe la lectura Given-When-Then**: el Background termina en `Then` y el escenario empieza con `Given` o directamente con `When`. En `05_menu.feature` el orden literal queda `Then` → `When`.
2. **El Background hace acciones de negocio**: iniciar sesión y verificar el catálogo. Un Background debería dejar el sistema en un estado conocido, no contar la historia completa.
3. **Acopla escenarios que no tienen relación**: un escenario de checkout o de menú falla si cambia un precio del catálogo, aunque el checkout o el menú funcionen bien.

No es un error de Cucumber: Cucumber no obliga a que Background tenga solo `Given`. Es un problema de **diseño BDD**, y por eso la devolución dice “parcialmente”.

**Recomendación:** Background con una sola precondición de alto nivel:

```gherkin
Background:
  Given he iniciado sesión como comprador estándar
```

Y que el escenario empiece con su propio `Given`/`When`/`Then`. La tabla del catálogo debe quedarse solo en `02_inventory.feature`, que es donde el catálogo es el objeto de prueba.

### 2.2. Pasos genéricos que no describen lo que ve el usuario

En `02_inventory.feature`:

```gherkin
Then debería ver la página de productos
When observo la lista de productos
Then debería ver exactamente estos productos y precios en el catálogo:
```

El `When observo la lista de productos` no afirma nada: en `inventorySteps.rb:5-8` solo guarda datos en variables. El `Then debería ver la página de productos` sí verifica algo, pero es genérico y **se repite** con la tabla que viene después. El docente tiene razón: ese `Then` podría eliminarse si la tabla ya dice exactamente qué productos y precios debe ver el usuario.

**Recomendación:** que el `Then` describa el resultado observable:

```gherkin
Then debería ver el encabezado "Products" y estos 6 productos con sus precios:
  | producto | precio |
```

Eliminar el `When observo...` si solo captura datos, o convertirlo en una acción real (“consulto el catálogo”). La idea es que un lector que no ve el código entienda qué se está comprobando.

### 2.3. El ordenamiento no prueba realmente el orden esperado

El paso actual en `inventorySteps.rb:48-65` hace esto:

```ruby
names = @app.product_names
expect(names).to eq(names.sort)
```

Eso compara la lista **consigo misma ordenada**. Puede pasar con una lista incompleta, con productos repetidos o, peor, con el orden por defecto. De hecho, el catálogo de SauceDemo ya viene en orden A-Z, así que el caso `Name (A to Z)` puede pasar aunque el `select` no haga nada. Es un **falso positivo**.

Además, `TC-09` solo valida el primer y el último producto, no toda la secuencia. Y en precios hay dos productos en `$15.99`, por lo que el orden entre ellos puede ser ambiguo si solo se comparan precios.

**Recomendación:**

- Comparar contra un orden esperado explícito, no contra `names.sort`.
- Verificar también que la opción seleccionada sea la elegida.
- Para A-Z, ordenar primero Z-A y después A-Z, para que el test demuestre que el cambio se aplicó.
- Para precios, validar la secuencia completa de nombres y precios, y definir qué se espera con el empate de `$15.99`.

### 2.4. “Inicio el pago” y “página 404” no describen la acción

`04_checkout.feature:25` dice:

```gherkin
And inicio el pago
```

El step solo hace `@app.start_checkout`, que hace clic en `[data-test="checkout"]`. Para el usuario final, la acción es “presiono el botón Checkout” o “selecciono Checkout en el carrito”. “Inicio el pago” describe el resultado, no la interacción.

`06_problem_user.feature:37` dice:

```gherkin
Then debería ser redirigido a la página 404 de Sauce Labs
```

El step solo verifica que la URL empiece con `https://saucelabs.com/error/404`. No valida que el usuario vea una página de error. Además, “página 404” no es lo mismo que “una página con el error 404”. La observación del docente es correcta.

**Recomendación:**

```gherkin
Then debería ver la página de error 404 de Sauce Labs con el mensaje "Page Not Found"
```

Y en el step, validar URL **y** contenido visible (título, encabezado o texto de error). Si el sitio externo puede cambiar, etiquetarlo como `@external` y excluirlo del smoke.

### 2.5. Validaciones rigurosas parciales: ejemplos concretos

Además de lo anterior, estos casos son débiles:

- **TC-11 (carrito vacío)** en `03_cart.feature:77-83`: `intento iniciar el pago` puede dejar al usuario en el carrito o en la página de información, y las dos aserciones (`no veo el resumen`, `no puedo completar`) pueden pasar sin haber probado el checkout. El botón `Finish` nunca está en la página de información, así que `no puedo completar mi compra` es casi tautológico.
- **Detalle del producto** (`inventorySteps.rb:88-90`): solo compara el nombre. No valida URL, precio, descripción, imagen ni botón.
- **“No debería ver el resumen del pedido”** (`checkoutSteps.rb:44-46`): solo comprueba que no exista `subtotal-label`. Si el usuario quedó en cualquier otra página, pasa. Debería afirmar también en qué página está.
- **“Debería estar en el sitio web de Sauce Labs”** (`menuSteps.rb:40-42`): solo valida la URL. No valida contenido. Depende de un sitio externo.
- **“Cada producto del carrito debería tener cantidad 1”** (`cartSteps.rb:65-69`): valida que las cantidades sean únicas, pero no que estén los productos esperados.
- **“El carrito debería estar vacío”**: solo verifica que no haya ítems. No verifica que no haya cantidades, precios ni botón de checkout.

La devolución “Validaciones Rigurosas: Parcial” está bien justificada. No es que no haya validaciones; es que algunas se quedan en “la página existe” o “el elemento no está”, sin afirmar el comportamiento de negocio.

### 2.6. Hallazgo confirmado en exploración: TC-11 no solo es débil, es un falso positivo

Hice una exploración en headless con `standard_user` y carrito vacío:

1. El carrito vacío muestra el botón **Checkout** habilitado.
2. Al presionarlo se llega a `checkout-step-one.html`.
3. Al completar los datos y continuar se llega a `checkout-step-two.html` con `Item total: $0`, `Tax: $0.00`, `Total: $0.00`.
4. Al presionar **Finish** se llega a `checkout-complete.html` con “Thank you for your order!”.

Es decir: **SauceDemo permite completar un pedido con el carrito vacío**. El escenario actual pasa porque se detiene antes de continuar y solo comprueba que no está el botón `Finish` en la página de información, donde nunca está. Es un falso positivo claro.

**Decisión:** documentar el comportamiento real y etiquetarlo como defecto (`@defect`), en lugar de dejar un escenario que “pasa” sin probar lo que dice probar. Si se quiere exigir el comportamiento correcto, debería quedar como `@known-defect` y excluirse del CI hasta que la aplicación lo corrija.

---

## 3. Recomendaciones propias que no aparecen en la devolución

### 3.1. El catálogo está repetido en todos lados

La misma tabla de 6 productos aparece en `02`, `03`, `04`, `05` y `06`, y también como `SauceDemo::STANDARD_CATALOG` en `constants.rb`. Eso genera:

- mantenimiento duplicado si cambia un precio;
- escenarios de checkout/menú que fallan por un problema del catálogo;
- ejecuciones más lentas, porque el Background valida el catálogo en cada escenario y en cada fila de un `Scenario Outline`.

**Recomendación:** una sola fuente de verdad en `constants.rb` y un paso reutilizable:

```gherkin
Then debería ver el catálogo estándar
```

La tabla explícita puede quedar solo en el feature de catálogo, donde el detalle aporta valor.

### 3.2. Reintentos, `sleep` y recuperación por URL directa pueden ocultar defectos

En `saucedemoPage.rb`:

- `submit_login` intenta iniciar sesión hasta **6 veces** (`96-169`).
- Si falla, `recover_catalog` refresca o visita directamente `/inventory.html` (`177-186`).
- Hay `sleep 0.1`, `sleep 0.2`, `sleep 0.5` en varios métodos.
- Hay clics por JavaScript (`click_login_with_js`) como fallback.

Eso hace que la suite sea más “verde”, pero también puede hacer que **una regresión real de login pase**. Para un trabajo de calidad, el test debe fallar cuando el usuario no puede iniciar sesión, no recuperarse por atrás. Además, visitar `/inventory.html` directamente rompe la perspectiva del usuario y puede saltarse un error de navegación.

**Recomendación:** un solo flujo real, con esperas de Capybara (`find`, `has_css?` con `wait`) y sin reintentos globales. Si `performance_glitch_user` necesita más tiempo, se resuelve con un `wait` mayor en ese escenario etiquetado, no reintentando todos los logins. Los `sleep` fijos deben reemplazarse por esperas por condición. Los clics por JS deben quedar solo como excepción documentada, no como camino normal.

### 3.3. El POM existe, pero está monolítico y mezcla responsabilidades

`SauceDemoPage` tiene **590 líneas** y contiene login, catálogo, carrito, checkout, menú, imágenes, validaciones visuales, limpieza de estado, logging y recuperación. Técnicamente es un Page Object, pero no está separado por página. Además, tiene lógica que no debería estar en un POM:

- `clean_state`, que navega y borra `localStorage`;
- `debug_log`, que escribe archivos;
- `recover_catalog`, que hace recuperación de test;
- `visit_path`, que visita URLs directamente.

**Recomendación:** dividir en `LoginPage`, `InventoryPage`, `CartPage`, `CheckoutPage`, `MenuComponent` y una `BasePage`. Mover `clean_state`/`debug_log` a hooks o helpers. Usar un módulo `World` para exponer `app` o las páginas, en lugar de depender de `@app` creado en el `Before`.

No es obligatorio para aprobar, pero es la diferencia entre “usar POM” y “usar POM de forma mantenible”.

### 3.4. El CI pierde la evidencia de los fallos

El workflow ejecuta bien Cucumber y publica `reports/reportExecution.html`, pero el hook `After` guarda screenshots y `.txt` en `reports/screenshots/`, y el artifact solo sube el HTML. En GitHub Actions, **esas capturas no se descargan**. Entonces, si falla un escenario en CI, se pierde la evidencia visual.

**Recomendación rápida:**

```yaml
- name: Guardar reporte y evidencias
  if: always()
  uses: actions/upload-artifact@v4
  with:
    name: cucumber-report-${{ github.run_number }}
    path: reports/
```

Y en el `After`, además de guardar el archivo, adjuntarlo al reporte HTML con `embed`/`attach` de Cucumber. Así el reporte es autocontenido y no depende de archivos sueltos.

### 3.5. IDs duplicados y features con alcance mezclado

Hay IDs repetidos:

- `CA02` en `05_menu` y `07_user_profiles`.
- `CA03` en `05_menu` y `06_problem_user`.
- `CA04` en `03_cart` y `07_user_profiles`.
- `CA05b` en `05_menu` y `07_user_profiles`.
- `CA06` en `01_login`, `02_inventory` y `03_cart`.

Si en Trello se usan esos IDs, la trazabilidad se vuelve ambigua. Además, hay features con alcance mezclado:

- `06_problem_user.feature` se llama “Imágenes de los productos” pero incluye el 404 del menú About.
- `03_cart.feature` incluye TC-11, que es checkout.
- `01_login.feature` incluye TC-14/14b, que son de perfil de usuario/performance.

**Recomendación:** IDs únicos por escenario y tags de trazabilidad, por ejemplo `@HU01 @TC-01`. Mover cada escenario al feature que corresponde. Esto también facilita explicar la relación con el board.

### 3.6. Datos hardcodeados y detalles de implementación

- `inventorySteps.rb:120-122` usa `Array.new(6, expected_label)`. Si mañana hay 7 productos, el test falla por el número, no por el comportamiento. Usar `SauceDemo::STANDARD_CATALOG.size`.
- `product_prices` convierte a `float` (`saucedemoPage.rb:240-242`). Para dinero es mejor `BigDecimal` o comparar strings formateados.
- En `04_checkout.feature:106-110`, la tabla de TC-10 incluye una columna `precio`, pero el step `he agregado los siguientes productos al carrito` (`inventorySteps.rb:22-26`) solo usa `producto`. La columna no se valida; o se usa para calcular el subtotal o se elimina.
- `summary_value` hace `text.split(':').last` (`saucedemoPage.rb:463-465`). Si el texto cambia o el valor tiene `:`, se rompe. Es más robusto buscar el elemento de valor o usar una expresión regular.
- `env.rb:38-45` modifica `Capybara::Selenium::Driver::ChromeDriver#reset!` por dentro. Es frágil ante actualizaciones de Capybara. Convendría resolver el estado con `Capybara.reset_sessions!` y hooks, no parcheando una clase interna.

### 3.7. README y entorno

El README está muy bien para ser un proyecto de estudiante, pero hay inconsistencias:

- Dice “objetivo del sprint: 45 escenarios”, mientras el checkpoint habla de **65 escenarios planeados** y **60 automatizados**.
- No queda claro qué significa cada cifra: definido, automatizado, ejecutado, aprobado.
- La estructura de carpetas del README no incluye `reports/screenshots` ni refleja exactamente el estado actual.
- El README dice Ruby 3.0.2 como referencia, pero el CI usa Ruby 3.3.
- Hay reportes viejos versionados (`reports/reportFinal.html`, `reports/smoke_report_grupo_4.html`) que pueden confundir. Mejor no versionar reportes generados; usar artifacts y un enlace al último run.

**Recomendación:** una tabla única con “definidos / automatizados / ejecutados / aprobados”, un badge de CI, la fecha y el commit de la última ejecución, y la misma versión de Ruby local y CI.

---

## 4. Ejemplos concretos de cambio

### Background de checkout

**Antes:**

```gherkin
Background:
  Given estoy en la página de inicio de sesión
  When ingreso el usuario "standard_user" ...
  And ingreso la contraseña ...
  And hago clic en el botón de iniciar sesión
  And estoy en la página de productos
  Then debería ver exactamente estos productos y precios en el catálogo:
    | producto | precio |
```

**Después:**

```gherkin
Background:
  Given he iniciado sesión como comprador estándar

Scenario: Revisar el total del pedido antes de pagar
  Given tengo el producto "Sauce Labs Backpack" en el carrito
  And estoy en la página de información de pago
  When completo mis datos de entrega con nombre "Luisa", apellido "Perez" y código postal "12345"
  And continúo al resumen del pedido
  Then debería ver el subtotal "$29.99", el impuesto "$2.40" y el total "$32.39"
```

La tabla del catálogo desaparece de checkout. El escenario cuenta una historia de usuario, no la preparación del entorno.

### Ordenamiento

**Antes:**

```ruby
names = @app.product_names
expect(names).to eq(names.sort)
```

**Después:**

```ruby
EXPECTED_ORDER = {
  'Name (A to Z)' => SauceDemo::STANDARD_CATALOG.keys,
  'Name (Z to A)' => SauceDemo::STANDARD_CATALOG.keys.reverse
}

Then('los productos deberían estar ordenados por {string}') do |order|
  names = @app.product_names
  expect(names).to match_array(SauceDemo::STANDARD_CATALOG.keys)
  # comparar contra el orden esperado, no contra names.sort
end
```

Y en el feature, para A-Z, ordenar primero Z-A para que el cambio sea real. Para precios, validar que la secuencia sea no decreciente/no creciente y que estén todos los productos; el empate de `$15.99` impide exigir un orden arbitrario entre esos dos.

### TC-11

**Antes:**

```gherkin
When intento iniciar el pago
Then no debería ver el resumen del pedido
And no puedo completar mi compra
```

**Después (comportamiento real documentado como defecto):**

```gherkin
When intento iniciar el pago
And completo mis datos de entrega con nombre "Ana", apellido "Perez" y código postal "12345"
And continúo al resumen del pedido
Then el total debería ser "$0.00"
When confirmo mi pedido
Then debería ver la confirmación "Thank you for your order!"
```

Si se quiere exigir el comportamiento correcto, el escenario debe quedar como `@known-defect` y excluirse del CI hasta que SauceDemo lo corrija.

---

## 5. Plan priorizado

| Prioridad | Cambio | Impacto |
|---|---|---|
| **Alta** | Rediseñar Backgrounds: solo `Given` de precondición y quitar la tabla del catálogo de checkout/carrito/menú | Corrige la observación principal y mejora velocidad y cohesión |
| **Alta** | Reforzar TC-11, detalle, “no ver resumen”, 404 y ordenamiento | Sube “Validaciones Rigorosas” de parcial a completo |
| **Alta** | Eliminar reintentos, `sleep` fijos y `recover_catalog` por URL directa | Evita falsos positivos y hace la suite más confiable |
| **Alta** | Subir `reports/` completo al artifact y adjuntar screenshots al HTML | Evidencia real de fallos en CI |
| **Media** | Dividir `SauceDemoPage` en páginas/componentes y mover lógica de test a hooks | POM mantenible y explicable |
| **Media** | IDs únicos, tags de trazabilidad y separar features por alcance | Trazabilidad con Trello y claridad |
| **Media** | Fuente única de datos, `BigDecimal`, quitar columnas sin uso | Menos mantenimiento y menos falsos fallos |
| **Baja** | README con cifras unificadas, badge de CI, Ruby alineado y reportes viejos fuera del repo | Documentación coherente |

---

## 6. Lo que está bien y no tocaría

- Uso mayoritario de `data-test` para selectores: es más robusto que XPath/CSS estructural.
- Buenas aserciones en login exitoso, totales, impuestos, contador del carrito y mensajes exactos.
- Uso correcto de tablas y `Scenario Outline` en login, checkout y catálogo.
- Hook `After` que solo actúa en fallos y guarda screenshot + texto: buena base, solo falta integrarlo al reporte.
- CI con GitHub Actions y artifact: ya es un plus frente a muchos trabajos.
- README detallado, constantes centralizadas y mensajes de error personalizados en las aserciones.
- `xpath_literal` para nombres con comillas: detalle técnico correcto.

## 7. Conclusión

El proyecto no está mal; el “parcial” es justo porque las debilidades están en la semántica BDD y en la fuerza de algunas validaciones, no en que falte infraestructura. Los cuatro cambios con mayor impacto para el próximo checkpoint son:

1. Backgrounds.
2. Ordenamiento.
3. TC-11.
4. Evidencia de CI.

Con esos cuatro, la devolución cambiaría bastante.

---

## 8. Estado de implementación en esta rama

Estas mejoras ya están aplicadas en `mejoras/checkpoint-3`:

| Mejora | Estado |
|---|---|
| Backgrounds reducidos a una precondición (`Given he iniciado sesión como...`) | Aplicado en los 7 features |
| Tabla del catálogo eliminada de carrito, checkout, menú y problem_user | Aplicado; solo queda en `02_inventory.feature` |
| Ordenamiento comparado contra el orden esperado de `STANDARD_CATALOG` | Aplicado; A-Z se prueba partiendo de Z-A |
| TC-09 valida la secuencia completa, no solo el primero y el último | Aplicado |
| TC-11 documentado como defecto real (`@defect`) | Aplicado; el carrito vacío permite completar la compra |
| Detalle del producto valida nombre, URL, precio y botón | Aplicado |
| “No ver el resumen” y “permanecer en información de pago” validan URL y página | Aplicado |
| Página 404 valida URL, título y texto visible | Aplicado |
| Pasos de “ver página de productos/inicio de sesión” validan también la URL | Aplicado |
| Reintentos de login (`6.times`), `click_login_with_js` y `recover_catalog` eliminados | Aplicado; un solo intento real |
| Hook `After` adjunta screenshot y texto al HTML, no solo al sistema de archivos | Aplicado |
| CI publica `reports/` completo (HTML + screenshots + texto) | Aplicado |
| IDs de escenario duplicados resueltos con prefijo de feature | Aplicado (`LOGIN-CA06`, `INV-CA06`, `CART-CA04`, `MENU-CA02`, `PROFILE-CA04`, etc.) |
| `Array.new(6)` reemplazado por el tamaño del catálogo | Aplicado |
| README alineado con 65 escenarios, 364 pasos y defecto TC-11 | Aplicado |

**Pendiente recomendado (no bloqueante):** dividir `SauceDemoPage` en páginas/componentes y mover `clean_state`/`debug_log` a hooks o helpers. Se dejó fuera de esta rama para no mezclar un refactor arquitectónico con las correcciones funcionales ya validadas.

**Validación:** última ejecución local completa en Chrome headless: **65/65 escenarios y 364/364 pasos en verde** (2026-12-10). El `dry-run` reporta 65 escenarios y 364 pasos, sin pasos indefinidos ni ambiguos.
