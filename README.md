# Tree Tops – Sitio web del lodge

Sitio web del lodge familiar **Tree Tops**, hecho en **Dart + [Jaspr](https://jaspr.site)** (modo estático, varias páginas) con **Arquitectura Limpia + SOLID**. Datos en **Firebase** (Firestore + Auth, por REST y sin backend propio). Se trabaja con un agente de IA (**Claude Code**) siguiendo la metodología **SDD → BDD → TDD**, con **CI/CD** en GitHub Actions.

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
| Reservar en Airbnb desde el calendario (o pedirlo a la familia) | [008](specs/008-reservar-airbnb/spec.md) | Huésped | dentro de `/cabanas/{id}` |
| Pulido visual y accesibilidad en todas las páginas | [009](specs/009-pulido-visual/spec.md) | Visitante | todas |
| Ubicación aproximada (Alangasí) con enlace al mapa | [010](specs/010-ubicacion/spec.md) | Visitante | `/cabanas`, `/cabanas/{id}` |

**Contenido:** las descripciones, fotos, comodidades, precios, capacidades, enlaces de Airbnb y la ubicación de las tres cabañas son reales (los dio la familia). Falta solo la **frase del lodge** (`content/home.json`, marcada `PENDIENTE`; mientras tanto la portada muestra la ubicación). El logo es provisional.

## Capturas

| Inicio | Detalle y calendario | Panel de la familia |
|---|---|---|
| ![Página de inicio con la portada y las fotos de las cabañas](evidencias/capturas/01-inicio.png) | ![Detalle de la Casa del Árbol con comodidades, ubicación y calendario](evidencias/capturas/03-detalle-calendario.png) | ![Panel con las solicitudes pendientes y aprobadas](evidencias/capturas/07-panel-solicitudes.png) |

Todas las capturas están en [evidencias/](evidencias/README.md) y se regeneran con `npm run capturas`.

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
   - instala los skills oficiales de Jaspr en `.agents/skills/`
   - instala Chromium para las pruebas
   - crea el primer commit
3. Abre la carpeta en **VS Code** con las extensiones **Dart** y **Claude Code**.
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

**Hooks del agente** (bloque avanzado, [docs/hooks.md](docs/hooks.md)): en Claude Code, `.claude/settings.json` corre `dart format` y `dart analyze` después de cada edición de un `.dart`, y bloquea el push directo a `main`, el force push, los borrados recursivos y la lectura de `.env`.

> **Nota sobre `spec/`:** las indicaciones del curso piden la carpeta `spec/`. Aquí se llama `specs/` (plural) porque hay una carpeta por feature (`specs/001-home/` … `specs/010-ubicacion/`) más la constitución y las plantillas. Los escenarios BDD de cada spec están en `features/`.

Con Claude Code, el agente sigue `AGENTS.md` y los skills de `.agents/skills/` en cada feature. (El workflow `/nueva-feature` de `.agents/workflows/` es para Google Antigravity, viene del andamiaje inicial y no se usó.)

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
scripts/             setup.ps1, verificar.ps1 y hooks/ (hooks del agente)
.claude/settings.json  Hooks de Claude Code (calidad y seguridad)
bin/                 sincronizar_airbnb.dart (lo corre GitHub Actions cada hora)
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
| `npm run hooks:test` | Pruebas de las reglas de los hooks del agente |
| `.\scripts\verificar.ps1` | Formato + análisis + tests + build + hooks + reglas + BDD |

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
| [docs/hooks.md](docs/hooks.md) | Bloque avanzado: hooks de calidad y seguridad, con evidencia |
| [docs/bitacora_ia.md](docs/bitacora_ia.md) | Bitácora de uso de IA |
| [docs/retrospectiva.md](docs/retrospectiva.md) | Qué funcionó, qué no y próximos pasos |
| [docs/despliegue.md](docs/despliegue.md) | Firebase Hosting, cuentas de la familia y dominio |
| [evidencias/](evidencias/README.md) | Capturas del sitio (generadas con `npm run capturas`) |

## Autor

Proyecto **individual** (opción de la sección 2 de las indicaciones; ver [docs/propuesta.md](docs/propuesta.md)) de José Ignacio Andrade para *Programación Asistida de Aplicaciones*, USFQ, semestre 2026-10. Como no hay un segundo integrante, los PRs no tienen revisión cruzada: cada uno se revisa con el CI en verde, la verificación local y la revisión del autor.

## Licencia y créditos

- Código: [MIT](LICENSE) © 2026 José Ignacio Andrade.
- Fotos de las cabañas y contenido del lodge: de la familia propietaria de Tree Tops.
- Logo: provisional, entregado por el autor.
- Tipografías: [Cormorant Garamond](https://fonts.google.com/specimen/Cormorant+Garamond) e [Inter](https://fonts.google.com/specimen/Inter), servidas por Google Fonts bajo la SIL Open Font License 1.1.
- Dependencias: ver `pubspec.yaml` y `package.json` (cada una con su licencia).
