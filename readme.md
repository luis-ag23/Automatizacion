# Automatización de pruebas — SauceDemo

Framework de pruebas funcionales automatizadas para [SauceDemo (Swag Labs)](https://www.saucedemo.com/), desarrollado con **Ruby, Cucumber, Capybara, Selenium WebDriver y RSpec**. Los comportamientos se describen en **Gherkin** y las interacciones con la interfaz se concentran en una clase de tipo **Page Object**.

## 1. Estado del proyecto

El repositorio incluido en el ZIP contiene **6 archivos `.feature` y 31 escenarios ejecutables definidos**, contando cada fila de `Examples` de los `Scenario Outline` como una ejecución independiente.

| Archivo | Alcance | Escenarios definidos |
| --- | --- | ---: |
| `01_login.feature` | Inicio de sesión, credenciales inválidas, acceso sin sesión y perfil con latencia | 7 |
| `02_inventory.feature` | Catálogo, ordenamiento, detalle y consistencia con el carrito | 8 |
| `03_cart.feature` | Eliminación, conservación de productos y carrito vacío | 3 |
| `04_checkout.feature` | Compra, importes, validaciones, recuperación y navegación | 9 |
| `05_menu.feature` | Logout, Reset App State y acceso tras cerrar sesión | 3 |
| `06_problem_user.feature` | Detección de referencias a imágenes defectuosas | 1 |
| **Total** | | **31** |

- **Objetivo del sprint:** automatizar 45 escenarios.
- **Escenarios definidos actualmente:** 31 de 45 (aproximadamente 68,9 % del objetivo por cantidad definida).
- **Escenarios adicionales necesarios para alcanzar el objetivo:** 14.
- **Escenarios etiquetados `@smoke`:** 4.

**Importante:** «definidos» no equivale a «ejecutados y aprobados». Los archivos HTML de `reports/` corresponden a ejecuciones previas; para conocer el estado de los 31 escenarios actuales es necesario volver a ejecutar la suite y generar un reporte nuevo.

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
4. Instalar las dependencias usadas por el proyecto:

```powershell
gem install cucumber -v 9.2.1 --no-document
gem install capybara -v 3.40.0 --no-document
gem install selenium-webdriver -v 4.26.0 --no-document
gem install rspec -v 3.13.2 --no-document
```

Comprobar la instalación:

```powershell
ruby -v
cucumber --version
```

**Nota:** el ZIP no contiene `Gemfile`; por tanto, este README mantiene la instalación directa con `gem install` en lugar de indicar `bundle install`.

## 4. Ejecución de pruebas

Ejecutar estos comandos desde la carpeta raíz del proyecto.

### Ejecutar todos los escenarios

```powershell
cucumber features --publish-quiet
```

### Ejecutar un archivo específico

```powershell
cucumber features/01_login.feature --publish-quiet
```

### Ejecutar únicamente los escenarios Smoke Test

```powershell
cucumber features --tags @smoke --publish-quiet
```

Actualmente hay **4 escenarios** marcados con `@smoke`; la etiqueta no se ha aplicado todavía a todos los escenarios que podrían formar parte del Smoke Test final.

### Ejecutar sin mostrar Chrome (modo headless)

En **PowerShell**:

```powershell
$env:HEADLESS='true'
cucumber features --publish-quiet
Remove-Item Env:HEADLESS
```

En **CMD**:

```cmd
set HEADLESS=true
cucumber features --publish-quiet
set HEADLESS=
```

Por defecto, Chrome se abre en modo visible. La configuración establece una ventana de **1600 × 1000** en la esquina superior izquierda de la pantalla. Se recomienda no interactuar manualmente con ella mientras se ejecutan las pruebas.

## 5. Generar un reporte HTML

La carpeta `reports/` ya existe en el proyecto. Para generar o actualizar el reporte de ejecución:

```powershell
cucumber features --publish-quiet --format html --out reports/reportExecution.html
```

Abrir `reports/reportExecution.html` en un navegador para consultar los resultados de **esa ejecución**. Si deseas conservar el reporte anterior, utiliza otro nombre de archivo en `--out`.
La configuración de soporte carga el JavaScript del formatter en modo binario para evitar que Windows trunque el reporte al encontrar un carácter Ctrl+Z.

Un reporte debe indicar de forma verificable cuántos escenarios y pasos **pasaron, fallaron o quedaron pendientes**. No debe usarse un reporte antiguo para acreditar que las pruebas actuales funcionan.

## 6. Estructura de carpetas

```text
Automatizacion/
├── features/
│   ├── 01_login.feature
│   ├── 02_inventory.feature
│   ├── 03_cart.feature
│   ├── 04_checkout.feature
│   ├── 05_menu.feature
│   ├── 06_problem_user.feature
│   ├── step_definitions/
│   │   ├── loginSteps.rb
│   │   ├── inventorySteps.rb
│   │   ├── cartSteps.rb
│   │   ├── checkoutSteps.rb
│   │   ├── menuSteps.rb
│   │   ├── problemUserSteps.rb
│   │   └── saucedemoPage.rb
│   └── support/
│       └── env.rb
├── reports/
│   ├── reportExecution.html
│   └── reportSprintAdvanced.html
└── readme.txt             # README original del ZIP
```

**Funciones principales:**

- `features/*.feature`: especificación funcional en Gherkin (`Feature`, `Scenario`, `Given`, `When`, `Then`).
- `features/step_definitions/*Steps.rb`: implementación de los pasos y verificaciones.
- `features/step_definitions/saucedemoPage.rb`: clase `SauceDemoPage` con selectores y acciones sobre la interfaz.
- `features/support/env.rb`: inicialización de Capybara/Selenium, configuración de Chrome, tiempo de espera de 10 segundos y hook `Before`.
- `reports/`: reportes HTML generados en ejecuciones anteriores.

## 7. Datos de prueba

**Aplicación:** https://www.saucedemo.com/

| Usuario de demostración | Uso en el proyecto |
| --- | --- |
| `standard_user` | Flujo funcional normal |
| `locked_out_user` | Rechazo de acceso |
| `performance_glitch_user` | Comprobación de funcionalidad con latencia |
| `problem_user` | Detección de imágenes problemáticas |

**Contraseña pública de demostración:** `secret_sauce`.

Son cuentas de pruebas provistas por SauceDemo; no se deben utilizar credenciales personales.

## 8. Relación con las historias de usuario de Trello

| Historia | Alcance | Ubicación en el código |
| --- | --- | --- |
| HU01 | Autenticación | `01_login.feature` |
| HU02 | Catálogo y ordenamiento | `02_inventory.feature` |
| HU03 | Detalle de productos | Parte de `02_inventory.feature` |
| HU04 | Carrito de compras | `03_cart.feature` y escenarios relacionados |
| HU05 | Checkout | `04_checkout.feature` |
| HU06 | Menú, Reset y Logout | `05_menu.feature` |
| HU07 | Usuarios especiales | `06_problem_user.feature` y escenarios específicos de `01_login.feature` |
| HU08 | Catálogo dinámico | **Sin archivo `.feature` específico en este ZIP** |

Esta tabla indica dónde se encuentran los escenarios actuales; **no certifica que todos los criterios de aceptación de cada HU ya estén automatizados**. El backlog de Trello incluye más escenarios que el código de esta versión.

## 9. Recomendaciones para continuar el sprint

1. Ejecutar nuevamente los **31 escenarios actuales** y conservar el informe HTML actualizado.
2. Corregir las pruebas fallidas o con aserciones insuficientes antes de contabilizarlas como aprobadas.
3. Seleccionar e implementar **14 escenarios adicionales** para alcanzar el objetivo de 45.
4. Revisar la cobertura de etiquetas `@smoke` para que refleje los flujos críticos de autenticación, catálogo, carrito y checkout.
5. Mantener sincronizados **Trello, los archivos `.feature`, el código y los reportes de ejecución**.
6. Registrar en cada tarjeta el responsable, estado, archivo asociado y evidencia verificable.

---

**Estado de este README:** actualizado conforme a los archivos presentes en `Automatizacion.zip`, sin afirmar que se haya ejecutado satisfactoriamente la versión completa de 31 escenarios.
