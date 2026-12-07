# Tree Tops – Sitio web del lodge

Sitio web del lodge familiar **Tree Tops**, hecho en **Dart + [Jaspr](https://jaspr.site)** (modo estático, varias páginas) con **Arquitectura Limpia + SOLID**. Se trabaja en **Google Antigravity** con la metodología **SDD → BDD → TDD** y **CI/CD** en GitHub Actions.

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
docs/                Guías (despliegue)
```

## Comandos útiles

| Comando | Qué hace |
|---|---|
| `jaspr serve` | Servidor de desarrollo con recarga automática |
| `dart test` | Tests unitarios y de componentes |
| `npm run bdd` | Escenarios BDD (levanta el sitio automáticamente) |
| `jaspr build` | Sitio estático en `build/jaspr/` |
| `.\scripts\verificar.ps1` | Formato + análisis + tests + build + BDD |

Despliegue: ver [docs/despliegue.md](docs/despliegue.md).
