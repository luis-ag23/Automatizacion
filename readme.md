# Automatización de pruebas — SauceDemo

Framework de pruebas funcionales automatizadas para [SauceDemo (Swag Labs)](https://www.saucedemo.com/), desarrollado con **Ruby, Cucumber, Capybara, Selenium WebDriver y RSpec**. Los comportamientos se describen en **Gherkin** y las interacciones con la interfaz se concentran en una clase de tipo **Page Object**.

## 1. Estado del proyecto

El repositorio contiene **7 archivos `.feature` y 65 escenarios ejecutables definidos**, contando cada fila de `Examples` de los `Scenario Outline` como una ejecución independiente.

| Archivo | Alcance | Escenarios definidos |
| --- | --- | ---: |
| `01_login.feature` | Inicio de sesión, credenciales inválidas, acceso sin sesión y cierre del mensaje de error | 9 |
| `02_inventory.feature` | Catálogo, ordenamiento, detalle y consistencia con el carrito | 16 |
| `03_cart.feature` | Eliminación, conservación de productos, contador y carrito vacío | 7 |
| `04_checkout.feature` | Compra, importes, validaciones, recuperación y navegación | 14 |
| `05_menu.feature` | Menú, Logout, Reset App State y acceso tras cerrar sesión | 9 |
| `06_problem_user.feature` | Imágenes defectuosas y redirección del enlace About | 2 |
| `07_user_profiles.feature` | Comportamiento de cuentas estándar, bloqueada, lenta, con errores y visual | 8 |
| **Total** | | **65** |

- **Objetivo del sprint (board/checkpoint):** 65 escenarios planificados.
- **Escenarios definidos actualmente:** 65.
- **Escenarios etiquetados `@smoke`:** 10.
- **Última ejecución local:** 65/65 escenarios y 364/364 pasos en verde (2026-12-10, Chrome headless).
- **Defecto conocido:** `TC-11` documenta que SauceDemo permite completar un pedido con el carrito vacío; está etiquetado `@defect`.

**Importante:** «definido» no equivale a «ejecutado y aprobado». Los reportes generados en `reports/` corresponden a una ejecución concreta y no se versionan; el reporte de la última ejecución se genera en `reports/reportExecution.html` y en GitHub Actions. No debe usarse un reporte antiguo como evidencia de los cambios actuales.

## 2. Tecnologías

- **Ruby:** lenguaje de implementación.
- **Cucumber:** ejecución de escenarios BDD escritos en Gherkin.
- **Capybara:** interacción con la interfaz web.
- **Selenium WebDriver:** automatización de Google Chrome.
- **RSpec Expectations:** aserciones de resultados esperados.
- **Page Object:** encapsulación de selectores y acciones mediante `SauceDemoPage`.

El proyecto original indica como entorno de referencia **Windows con Ruby 3.0.2 + Devkit** y las versiones de gemas enumeradas a continuación. Estas versiones se conservaron del `readme.txt` original; no se ha verificado aquí su instalación en otro equipo.

## 3. Instalación y requisitos

1. Instalar **Ruby con Devkit** en Windows y comprobar que `ruby -v` y `gem -v` funcionan en la terminal.
2. Instalar **Google Chrome**.
3. Abrir PowerShell o CMD en la carpeta raíz `Automatizacion`.
4. Instalar las dependencias declaradas en el `Gemfile`:

```powershell
bundle install
```

Comprobar la instalación:

```powershell
ruby -v
bundle exec cucumber --version
```

**Nota:** el `Gemfile` fija las versiones de Cucumber, Capybara, Selenium WebDriver y RSpec; `Gemfile.lock` conserva las versiones resueltas para que el entorno local y GitHub Actions usen las mismas. Si se prefiere no usar Bundler, las gemas también pueden instalarse con `gem install`, pero `bundle exec` es la forma recomendada.

## 4. Ejecución de pruebas

Ejecutar estos comandos desde la carpeta raíz del proyecto.

### Ejecutar todos los escenarios

```powershell
bundle exec cucumber features --publish-quiet
```

### Ejecutar un archivo específico

```powershell
bundle exec cucumber features/01_login.feature --publish-quiet
```

### Ejecutar únicamente los escenarios Smoke Test

```powershell
bundle exec cucumber features --tags @smoke --publish-quiet
```

Actualmente hay **10 escenarios** marcados con `@smoke`, distribuidos entre autenticación, catálogo, checkout, menú y el flujo de compra del comprador estándar.

### Ejecutar sin mostrar Chrome (modo headless)

En **PowerShell**:

```powershell
$env:HEADLESS='true'
bundle exec cucumber features --publish-quiet
Remove-Item Env:HEADLESS
```

En **CMD**:

```cmd
set HEADLESS=true
bundle exec cucumber features --publish-quiet
set HEADLESS=
```

Por defecto, Chrome se abre en modo visible. La configuración establece una ventana de **1600 × 1000** en la esquina superior izquierda de la pantalla. Se recomienda no interactuar manualmente con ella mientras se ejecutan las pruebas.

## 5. Generar un reporte HTML

La carpeta `reports/` ya existe en el proyecto. Para generar o actualizar el reporte de ejecución:

```powershell
bundle exec cucumber features --publish-quiet --format html --out reports/reportExecution.html
```

Abrir `reports/reportExecution.html` en un navegador para consultar los resultados de **esa ejecución**. Si deseas conservar el reporte anterior, utiliza otro nombre de archivo en `--out`.
La configuración de soporte carga el JavaScript del formatter en modo binario para evitar que Windows trunque el reporte al encontrar un carácter Ctrl+Z.

Un reporte debe indicar de forma verificable cuántos escenarios y pasos **pasaron, fallaron o quedaron pendientes**. No debe usarse un reporte antiguo para acreditar que las pruebas actuales funcionan.

## 6. Integración continua (GitHub Actions)

El repositorio incluye un workflow en `.github/workflows/cucumber.yml` que ejecuta la suite automáticamente en cada `git push` y también de forma manual desde la pestaña **Actions** (`workflow_dispatch`).

Qué hace la ejecución:

1. Se inicia una máquina virtual `ubuntu-24.04`, que ya incluye Google Chrome y ChromeDriver.
2. `ruby/setup-ruby@v1` instala Ruby 3.3 y, con `bundler-cache: true`, las gemas declaradas en el `Gemfile`.
3. Se ejecuta Cucumber con `HEADLESS=true`, por lo que Chrome corre sin interfaz gráfica:

```bash
bundle exec cucumber features --publish-quiet \
  --format progress \
  --format html --out reports/reportExecution.html
```

4. Aunque alguna prueba falle (`if: always()`), se publica la carpeta `reports/` completa como artefacto `cucumber-report-<número de ejecución>`, disponible durante 14 días. El artifact incluye el HTML, los screenshots y los volcados de texto; además, el hook `After` adjunta esas evidencias dentro del propio HTML.

Para revisar una ejecución: **Actions → SauceDemo - Cucumber → Pruebas BDD con Chrome → Artifacts → cucumber-report-...**. El job tiene un límite de 20 minutos.

Para ejecutar solo los escenarios críticos en CI, se puede sustituir el comando por:

```bash
bundle exec cucumber features --tags @smoke --publish-quiet
```

El push a `main` es la evidencia de CI; conviene adjuntar en la presentación una captura de la ejecución en verde y el reporte descargado.

## 7. Estructura de carpetas

```text
Automatizacion/
├── .github/
│   └── workflows/
│       └── cucumber.yml
├── docs/
│   └── analisis-checkpoint-2.md
├── features/
│   ├── 01_login.feature
│   ├── 02_inventory.feature
│   ├── 03_cart.feature
│   ├── 04_checkout.feature
│   ├── 05_menu.feature
│   ├── 06_problem_user.feature
│   ├── 07_user_profiles.feature
│   ├── step_definitions/
│   │   ├── loginSteps.rb
│   │   ├── inventorySteps.rb
│   │   ├── cartSteps.rb
│   │   ├── checkoutSteps.rb
│   │   ├── menuSteps.rb
│   │   ├── problemUserSteps.rb
│   │   ├── userProfileSteps.rb
│   │   └── saucedemoPage.rb
│   └── support/
│       ├── constants.rb
│       ├── env.rb
│       └── hooks.rb
├── reports/
│   ├── .gitkeep
│   ├── reportExecution.html   (generado, ignorado por Git)
│   └── screenshots/           (generado, ignorado por Git)
├── Gemfile
├── Gemfile.lock
└── readme.md
```

**Funciones principales:**

- `features/*.feature`: especificación funcional en Gherkin (`Feature`, `Scenario`, `Given`, `When`, `Then`).
- `features/step_definitions/*Steps.rb`: implementación de los pasos y verificaciones.
- `features/step_definitions/saucedemoPage.rb`: clase `SauceDemoPage` con selectores (CSS y XPath) y acciones sobre la interfaz.
- `features/support/constants.rb`: datos compartidos (URLs, catálogo esperado y datos de entrega).
- `features/support/env.rb`: inicialización de Capybara/Selenium, configuración de Chrome (ventana, modo headless con `HEADLESS=true`) y tiempo de espera de 10 segundos.
- `features/support/hooks.rb`: hooks `Before`/`After`; el `After` guarda captura de pantalla y volcado de texto cuando un escenario falla, y los adjunta al reporte HTML.
- `.github/workflows/cucumber.yml`: ejecución automática de la suite en GitHub Actions y publicación de `reports/` completo como artefacto.
- `Gemfile` y `Gemfile.lock`: dependencias y versiones resueltas para `bundle exec`.
- `docs/analisis-checkpoint-2.md`: análisis técnico del checkpoint, hallazgos y plan de mejoras.
- `reports/`: carpeta de salida; el HTML de la última ejecución y las capturas de fallos se generan localmente y no se versionan en Git.

## 8. Datos de prueba

**Aplicación:** https://www.saucedemo.com/

| Usuario de demostración | Uso en el proyecto |
| --- | --- |
| `standard_user` | Flujo funcional normal |
| `locked_out_user` | Rechazo de acceso |
| `performance_glitch_user` | Comprobación de funcionalidad con latencia |
| `problem_user` | Detección de imágenes problemáticas y redirección del enlace About |
| `error_user` | Detección de productos restringidos y errores de ordenamiento |
| `visual_user` | Detección de anomalías visuales y consistencia de precios |

**Contraseña pública de demostración:** `secret_sauce`.

Son cuentas de pruebas provistas por SauceDemo; no se deben utilizar credenciales personales.

## 9. Relación con las historias de usuario de Trello

| Historia | Alcance | Ubicación en el código |
| --- | --- | --- |
| HU01 | Autenticación | `01_login.feature` |
| HU02 | Catálogo y ordenamiento | `02_inventory.feature` |
| HU03 | Detalle de productos | Parte de `02_inventory.feature` |
| HU04 | Carrito de compras | `03_cart.feature` y escenarios relacionados |
| HU05 | Checkout | `04_checkout.feature` |
| HU06 | Menú, Reset y Logout | `05_menu.feature` |
| HU07 | Usuarios especiales | `06_problem_user.feature`, `07_user_profiles.feature` y escenarios específicos de `01_login.feature` |
| HU08 | Catálogo dinámico | Opción «Dynamic Catalog» validada en `05_menu.feature` |

Esta tabla indica dónde se encuentran los escenarios actuales; **no certifica que todos los criterios de aceptación de cada HU ya estén automatizados**. El backlog de Trello incluye más escenarios que el código de esta versión.

## 10. Recomendaciones para continuar el sprint

1. Ejecutar nuevamente los **65 escenarios actuales** y conservar el informe HTML actualizado.
2. Corregir las pruebas fallidas o con aserciones insuficientes antes de contabilizarlas como aprobadas.
3. El objetivo de **65 escenarios** está cubierto; no se requieren escenarios adicionales por cantidad.
4. Mantener la cobertura de etiquetas `@smoke` alineada con los flujos críticos de autenticación, catálogo, carrito y checkout (hoy son **10** escenarios).
5. Mantener sincronizados **Trello, los archivos `.feature`, el código y los reportes de ejecución**.
6. Registrar en cada tarjeta el responsable, estado, archivo asociado y evidencia verificable.
7. Revisar el defecto `TC-11` y decidir si se corrige la expectativa o se mantiene como `@defect` documentado.

## 11. Defectos conocidos

- **TC-11 — Carrito vacío:** SauceDemo permite iniciar el checkout, continuar al resumen y confirmar un pedido con el carrito vacío (`Total: $0.00`). El escenario documenta el comportamiento actual y está etiquetado `@defect`; el comportamiento esperado sería bloquear el checkout o impedir la confirmación. No debe confundirse este caso con una validación de “carrito vacío bloquea la compra”: la aplicación no lo bloquea.

---

**Estado de este README:** actualizado al 2026-12-10. La rama `mejoras/checkpoint-3` corrigió los Backgrounds, reforzó las validaciones de ordenamiento, TC-11, detalle y 404, y mejoró la evidencia de CI. La última ejecución local completa registró **65/65 escenarios y 364/364 pasos en verde** con Chrome headless. La validación final queda a cargo de GitHub Actions, que publica `reports/` completo y adjunta las capturas al HTML.
