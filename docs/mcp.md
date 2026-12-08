# MCP (Model Context Protocol) en Tree Tops

El **Model Context Protocol** es un estándar abierto para conectar un agente de IA con herramientas externas: el agente "ve" las herramientas que ofrece un servidor MCP y las llama, en vez de adivinar.

## 1. Servidor configurado: Dart MCP server

Para Claude Code: [`.mcp.json`](../.mcp.json) (en Windows lo lanza con `cmd /c`). El mismo servidor está en [`.agents/mcp_config.json`](../.agents/mcp_config.json), el formato de Antigravity:

```json
{
  "mcpServers": {
    "dart": { "command": "dart", "args": ["mcp-server"] }
  }
}
```

`dart mcp-server` viene con el Dart SDK (no se instala nada más). Le da al agente herramientas del propio SDK, entre ellas:

| Herramienta | Para qué sirve en este proyecto |
|---|---|
| Análisis estático (errores y avisos del analizador) | Ver los errores de `dart analyze` como datos estructurados y corregirlos antes del commit |
| Ejecutar tests | Correr `dart test` y leer qué falló (paso rojo/verde del TDD) |
| Formatear y aplicar correcciones (`dart format`, `dart fix`) | Mantener el estilo que exige el CI |
| Buscar paquetes en pub.dev y gestionar dependencias | Elegir y agregar paquetes (`http`, `get_it`, `mocktail`…) con la versión real, no una inventada |
| Resolver símbolos y documentación | Consultar la API real de Jaspr en vez de suponerla |

**Por qué se eligió:** el error más frecuente de la IA en este proyecto fue **inventar APIs** (por ejemplo, `OutlineWidth.length(...)` de Jaspr; ver la [bitácora](bitacora_ia.md), errores 5 y 6). Un servidor que consulta el SDK y el analizador reduce ese tipo de error.

## 2. Otras integraciones de contexto

| Integración | Qué aporta |
|---|---|
| **Skills** en `.agents/skills/` (`jaspr-*` oficiales, `sdd-spec`, `bdd-acceptance`, `tdd-cycle`, `clean-feature`, `content-lodge`) | Instrucciones versionadas que el agente carga según la tarea. No son MCP, pero cumplen un papel parecido: le dan contexto confiable |
| **Documentación de Jaspr para LLM** (`https://jaspr.site/llms.txt`, citada en `AGENTS.md`) | La versión actual de la API de Jaspr 0.23 |
| **Integración con el IDE** (Claude Code en VS Code) | El agente ve los diagnósticos del editor (por ejemplo, los avisos de lint de Markdown) y la selección actual |

## 3. Uso real en el proyecto

- **Agente usado:** solo **Claude Code** (extensión de VS Code). No se usó Antigravity ni otro agente.
- **Conexión:** el archivo `.agents/mcp_config.json` es el formato de Antigravity y Claude Code no lo lee. Para Claude Code se agregó [`.mcp.json`](../.mcp.json) en la raíz (en Windows, `dart` es un `.bat`, por eso se lanza con `cmd /c dart mcp-server`). Claude Code pide al autor **aprobar** el servidor antes de usarlo; el agente no puede aprobarlo solo (intentarlo desde la configuración fue bloqueado por los permisos de Claude Code). El autor lo aprobó y `claude mcp list` mostró `dart: ✔ Connected`.

### Sesión con el servidor MCP de Dart (2026-12-08)

Tarea: **revisar el estado del proyecto y comprobar contra el código real de Jaspr la API que la IA había inventado antes** (error 6 de la [bitácora](bitacora_ia.md)).

| Herramienta MCP | Qué se pidió | Resultado real |
|---|---|---|
| `roots` (`add`) | Registrar la carpeta del proyecto como raíz | `Success`. Las herramientas solo trabajan dentro de las raíces permitidas |
| `analyze_files` | Analizar todo el proyecto | `No errors` |
| `pub` (`outdated`) | Ver dependencias desactualizadas | "direct dependencies: all up-to-date". Hay versiones nuevas solo en herramientas de desarrollo (`build_runner` 2.17.1, `lints` 6.1.0, `test` 1.33.0…): no se actualizaron, porque cambiarlas no es parte del cierre y podría romper el build |
| `pub_dev_search` (`jaspr`) | Confirmar la versión de Jaspr en pub.dev | `jaspr` **0.23.5**, la misma del proyecto, 160/160 puntos, publicada por `schultek.dev` |
| `lsp` (`hover`) | Firma de `OutlineWidth` en `lib/core/theme.dart:80` | `(new) OutlineWidth(Unit unit)`, declarada en `package:jaspr/src/dom/styles/properties/box.dart` |
| `lsp` (`resolveWorkspaceSymbol`) | Buscar todo lo que se llama `OutlineWidth` | Solo el constructor `OutlineWidth(…)` y las clases privadas `_OutlineWidth` y `_KeywordOutlineWidth`: **no existe** `OutlineWidth.length` |
| `read_package_uris` | Listar `package:jaspr/src/dom/styles/properties/` | Los 19 archivos de propiedades CSS de Jaspr (`box.dart`, `grid.dart`, `spacing.dart`…) |
| `rip_grep_packages` | Buscar `class OutlineWidth` dentro de Jaspr | **Falló:** "ripgrep not found in PATH". Necesita `rg` instalado; se usó `read_package_uris` y `lsp` en su lugar |

**Conclusión:** el error 6 (`OutlineWidth.length(...)`) se habría evitado con una consulta de `lsp` antes de escribir el código: el servidor responde con la firma real del paquete instalado, no con lo que el modelo "recuerda". Lo mismo para las versiones: `pub_dev_search` y `pub outdated` dan el dato de pub.dev en vez de una versión inventada.

- **Otro servidor MCP usado:** el de la integración con VS Code (`claude-vscode`), que viene con Claude Code: le entrega al agente los **diagnósticos del editor** (`getDiagnostics`). Ejemplo real: al crear un archivo de prueba con un error de tipos, el agente recibió del IDE `invalid_assignment … severity: Error` junto con la salida del hook de calidad ([hooks.md](hooks.md)).
- **Antes de conectarlo** (specs 001–010), el agente usó los mismos comandos por la terminal (`dart analyze`, `dart test`, `dart format`, `jaspr build`). Los registra la bitácora.

## 4. Seguridad

- El servidor MCP corre **en local** con los permisos del usuario. No expone nada a la red.
- No se configuró ningún servidor MCP con acceso a Firebase de producción ni a GitHub con un token: los datos reales no quedan al alcance del agente.
- La configuración está versionada para que se pueda revisar en un Pull Request, y Claude Code exige que el autor apruebe el servidor antes del primer uso.
- La herramienta `pub` puede cambiar dependencias (`add`, `upgrade`); en la sesión documentada solo se usó `outdated`, que no modifica nada.
