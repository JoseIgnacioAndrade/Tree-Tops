# Tree Tops – Sitio web del lodge

Sitio web del lodge familiar **Tree Tops**, hecho en **Dart + [Jaspr](https://jaspr.site)** (modo estático, varias páginas) con **Arquitectura Limpia + SOLID**. Datos en **Firebase** (Firestore + Auth, por REST y sin backend propio). Se trabaja con agentes de IA (Google Antigravity y Claude Code) siguiendo la metodología **SDD → BDD → TDD**, con **CI/CD** en GitHub Actions.

## Qué hace

| Feature | Spec | Para quién | Ruta |
|---|---|---|---|
| Inicio | [001](specs/001-home/spec.md) | Visitante | `/` |
| Catálogo y detalle de cabañas | [002](specs/002-cabanas/spec.md) | Visitante | `/cabanas`, `/cabanas/{id}` |
| Calendario de disponibilidad | [003](specs/003-disponibilidad/spec.md) | Visitante | dentro de `/cabanas/{id}` |
| Solicitud de reserva | [004](specs/004-reserva/spec.md) | Huésped | `/reservar` |
| Panel de la familia (aprobar / rechazar, sin overbooking) | [005](specs/005-panel/spec.md) | Familia (con sesión) | `/panel` |
| Presentación visual (portada con fotos que rotan, tema oscuro) | [006](specs/006-presentacion/spec.md) | Visitante | `/` y todas |
| Calendarios vinculados con Airbnb (cada hora, enlaces en Secrets) | [007](specs/007-airbnb/spec.md) | Familia y visitante | sin ruta: GitHub Actions |

> El contenido real del lodge (descripciones, fotos, comodidades) sigue marcado como `PENDIENTE` en `content/` y debe completarlo la familia antes de publicar.

## Primeros pasos (una sola vez)

1. Instala:
   - [Dart SDK (stable)](https://dart.dev/get-dart)
   - [Git](https://git-scm.com)
   - [Node.js LTS](https://nodejs.org)
   - Opcional: [GitHub CLI](https://cli.github.com) y Firebase CLI (`npm i -g firebase-tools`)
2. Abre una terminal **PowerShell** en esta carpeta y ejecuta:
   ```powershell
   powershell -ExecutionPolicy Bypass -File .\scripts\setup.ps1
   ```
   Para además crear el repositorio privado en GitHub:
   ```powershell
   powershell -ExecutionPolicy Bypass -File .\scripts\setup.ps1 -CrearRepoGitHub
   ```
   El script:
   - genera la base de Jaspr
   - instala las dependencias de Dart y Node
   - instala los skills oficiales de Jaspr para Antigravity
   - instala Chromium para las pruebas
   - crea el primer commit
3. Abre la carpeta en **Antigravity** (*File → Open Folder*) e instala la extensión **Dart**.
4. Prueba el sitio en local: `jaspr serve` y abre http://localhost:8080.
5. Antes de cada PR, verifica todo de una vez:
   ```powershell
   .\scripts\verificar.ps1
   ```

## Cómo se trabaja

| Paso | Dónde | Herramienta |
|---|---|---|
| 1. **SDD**: escribir y aprobar la spec | `specs/NNN-<feature>/` | skill `sdd-spec` |
| 2. **BDD**: criterios de aceptación → Gherkin en español | `features/*.feature` | skill `bdd-acceptance` + playwright-bdd |
| 3. **TDD**: rojo → verde → refactor | `test/` y `lib/` | skill `tdd-cycle` + `jaspr_test` + `mocktail` |
| 4. **CI/CD**: PR → checks → merge → deploy | `.github/workflows/ci.yml` | GitHub Actions + Firebase Hosting |

En Antigravity, escribe **`/nueva-feature`** en el panel del agente para recorrer el ciclo completo.

## Estructura

```
AGENTS.md            Reglas que el agente sigue siempre
.agents/skills/      Skills propios + skills oficiales de Jaspr
.agents/workflows/   Workflows (/nueva-feature)
specs/               SDD: constitución, plantillas y una carpeta por feature
features/            BDD: escenarios Gherkin + steps (Playwright)
lib/core/            Código compartido
lib/features/<f>/    domain/ data/ presentation/
content/             Textos, precios y fotos del lodge (separados del código)
test/                Tests unitarios y de componentes (misma estructura que lib/)
scripts/             setup.ps1 y verificar.ps1
firestore.rules      Reglas de seguridad de Firestore
firestore-tests/     Pruebas de las reglas (Firebase Emulator)
docs/                Documentación del proyecto (ver abajo)
```

## Comandos útiles

| Comando | Qué hace |
|---|---|
| `jaspr serve` | Servidor de desarrollo con recarga automática |
| `dart test` | Tests unitarios y de componentes |
| `dart test --coverage-path=coverage/lcov.info` | Tests con reporte de cobertura ([docs/cobertura.md](docs/cobertura.md)) |
| `npm run bdd` | Escenarios BDD (levanta el sitio automáticamente) |
| `npm run bdd:emulador` | Escenarios BDD con Firebase Emulator (Firestore + Auth) |
| `npm run reglas` | Pruebas de las reglas de Firestore en el emulador |
| `npm run emulador` | Firebase Emulator para probar a mano (requiere Java) |
| `npm run sync:airbnb:emulador` | Trae los calendarios de Airbnb (enlaces en `.env`) al emulador ([docs/despliegue.md](docs/despliegue.md) §5) |
| `jaspr build` | Sitio estático en `build/jaspr/` |
| `.\scripts\verificar.ps1` | Formato + análisis + tests + build + BDD |

La configuración por entorno (Firestore, Auth) se pasa con `--dart-define-client`; los nombres están en [.env.example](.env.example). Sin ella, el sitio usa el emulador.

## Documentación

| Documento | Contenido |
|---|---|
| [docs/propuesta.md](docs/propuesta.md) | Problema, usuarios, alcance del MVP |
| [docs/arquitectura.md](docs/arquitectura.md) | Clean Architecture, decisiones y diagramas |
| [specs/](specs/) | Specs, planes y tareas de cada feature (SDD) |
| [docs/api.md](docs/api.md) | Llamadas REST a Firebase, modelo de datos y rutas |
| [docs/seguridad.md](docs/seguridad.md) | Permisos, amenazas, riesgos aceptados y checklist |
| [docs/investigacion.md](docs/investigacion.md) | Investigación: reglas + commits atómicos y pruebas con el emulador |
| [docs/cobertura.md](docs/cobertura.md) | Cobertura de pruebas por capa |
| [docs/mcp.md](docs/mcp.md) | Servidor MCP de Dart y otras integraciones del agente |
| [docs/bitacora_ia.md](docs/bitacora_ia.md) | Bitácora de uso de IA |
| [docs/retrospectiva.md](docs/retrospectiva.md) | Qué funcionó, qué no y próximos pasos |
| [docs/despliegue.md](docs/despliegue.md) | Firebase Hosting, cuentas de la familia y dominio |
| [evidencias/](evidencias/README.md) | Capturas del sitio (generadas con `npm run capturas`) |

## Licencia

[MIT](LICENSE) © 2026 José Ignacio Andrade.
