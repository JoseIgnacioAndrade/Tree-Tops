# Cobertura de pruebas – Tree Tops

Medición del 2026-12-07, al cerrar la spec 005 (rama `feature/005-panel`).

## Cómo se genera

```powershell
dart test --coverage-path=coverage/lcov.info --coverage-package=tree_tops_web
```

El reporte `coverage/lcov.info` no se versiona (`.gitignore`). Se puede ver con la extensión *Coverage Gutters* de VS Code o con `genhtml` (lcov).

## Resultado: tests de Dart (218)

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

Las reglas de Firestore tienen su propia suite: **38 pruebas** con `@firebase/rules-unit-testing` (`npm run reglas`). Lcov no las mide.

## Resumen de la estrategia

| Nivel | Herramienta | Cantidad |
|---|---|---|
| Unitarias y de componentes | `dart test` + `jaspr_test` + `mocktail` | 218 |
| Reglas de seguridad | `node --test` + Firebase Emulator | 38 |
| Aceptación (BDD) | playwright-bdd + Firebase Emulator | 46 escenarios |

La lógica de negocio (dominio y datos) está por encima del 93 %. Lo que queda con menos cobertura en Dart es código que solo funciona en el navegador, y lo cubren los escenarios BDD.
