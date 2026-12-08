# Cobertura de pruebas – Tree Tops

Medición del 2026-12-07, al cerrar la spec 010 (rama `feature/010-ubicacion`). Al final está la medición anterior (spec 005) para comparar.

## Cómo se genera

```powershell
dart test --coverage-path=coverage/lcov.info --coverage-package=tree_tops_web
```

El reporte `coverage/lcov.info` no se versiona (`.gitignore`). Se puede ver con la extensión *Coverage Gutters* de VS Code o con `genhtml` (lcov).

## Resultado: tests de Dart (301)

| Capa | Líneas cubiertas | Cobertura |
|---|---|---|
| `domain` (entidades y casos de uso, de las features y de `core/domain`) | 304 / 328 | **92,7 %** |
| `data` (repositorios, cliente REST, iCal, modelos) | 327 / 338 | **96,7 %** |
| `presentation` (ViewModels, vistas, componentes) | 640 / 1025 | **62,4 %** |
| `app` (composition roots y configuración de la sincronización) | 38 / 59 | 64,4 % |
| `core` (tema, encabezado, pie, página 404) | 27 / 155 | 17,4 % |
| **Total** | **1336 / 1905** | **70,1 %** |

El total bajó respecto de la spec 005 (79,6 %) porque entraron al reporte muchas líneas de **estilos** (las specs 006 y 009 agregaron CSS en `presentation` y en `core/theme.dart`), que no son lógica y se revisan con el BDD y las capturas. La lógica de negocio sigue por encima del 92 %.

## Medición anterior: spec 005 (218 tests)

| Capa | Líneas cubiertas | Cobertura |
|---|---|---|
| `domain` (entidades y casos de uso) | 271 / 291 | **93,1 %** |
| `data` (repositorios, cliente REST, modelos) | 268 / 276 | **97,1 %** |
| `presentation` (ViewModels, vistas, componentes) | 548 / 777 | **70,5 %** |
| `app` (`di_cliente.dart`) | 0 / 21 | 0 % |
| **Total** | **1087 / 1365** | **79,6 %** |

Los casos de uso, los ViewModels de la reserva y de la disponibilidad, el cliente REST de Firestore y los repositorios están entre el 96 % y el 100 %.

## Qué no cubren los tests de Dart, y por qué

| Código | Cobertura en `dart test` | Dónde se prueba |
|---|---|---|
| Componentes `@client`: `panel_familia.dart` (21 %), `formulario_reserva.dart` (30 %), `disponibilidad_calendario.dart` (35 %) | Baja: solo conectan la vista con el ViewModel y usan el navegador (foco, `kIsWeb`, `fetch`) | **Escenarios BDD** (Playwright, navegador real, Firebase Emulator) |
| Páginas (`home_page`, `cabanas_page`, `cabana_detalle_page`), `app.dart`, `di.dart`, `main.*.dart` | Fuera del reporte: ningún test de Dart las importa | `jaspr build` (falla si algo no compila) y **BDD** |
| `di_cliente.dart` (0 %) | Composition root del navegador; solo registra dependencias | BDD |
| `theme.dart` (0 %), `header.dart` (32 %) | Estilos y menú | BDD (navegación) y revisión visual |
| Interfaces de repositorio (`domain/repositories/`) | No tienen líneas ejecutables | — |

Las reglas de Firestore tienen su propia suite: **41 pruebas** con `@firebase/rules-unit-testing` (`npm run reglas`). Lcov no las mide.

## Resumen de la estrategia

| Nivel | Herramienta | Cantidad |
|---|---|---|
| Unitarias y de componentes | `dart test` + `jaspr_test` + `mocktail` | 301 |
| Reglas de seguridad | `node --test` + Firebase Emulator | 41 |
| Reglas de los hooks del agente | `node --test` | 6 |
| Aceptación (BDD), con revisión de accesibilidad (axe) | playwright-bdd + Firebase Emulator | 87 ejecuciones |

La lógica de negocio (dominio y datos) está por encima del 93 %. Lo que queda con menos cobertura en Dart es código que solo funciona en el navegador, y lo cubren los escenarios BDD.
