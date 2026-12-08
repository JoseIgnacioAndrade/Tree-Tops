# MCP (Model Context Protocol) en Tree Tops

El **Model Context Protocol** es un estándar abierto para conectar un agente de IA con herramientas externas: el agente "ve" las herramientas que ofrece un servidor MCP y las llama, en vez de adivinar.

> Las partes marcadas con **[COMPLETAR]** dependen de cómo trabajó el autor y las escribe él.

## 1. Servidor configurado: Dart MCP server

Archivo [`.agents/mcp_config.json`](../.agents/mcp_config.json):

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

- Herramienta del agente en la que se configuró el servidor MCP: [COMPLETAR: Antigravity, Claude Code u otra]
- Herramientas MCP que se usaron de verdad, y en qué tarea: [COMPLETAR]
- **Lo que se puede verificar de las sesiones con Claude Code (2026-12-07):** el servidor MCP de Dart (`.agents/mcp_config.json`) está configurado para Antigravity; en Claude Code **no** estuvo conectado. Sí se usó el servidor MCP de la integración con VS Code (`claude-vscode`): le entrega al agente los **diagnósticos del editor** (`getDiagnostics`). Ejemplo real: al crear un archivo de prueba con un error de tipos, el agente recibió del IDE `invalid_assignment … severity: Error` junto con la salida del hook de calidad ([hooks.md](hooks.md)).
- Cuando el servidor MCP no estaba conectado, el agente usó los mismos comandos por la terminal (`dart analyze`, `dart test`, `dart format`, `jaspr build`), con el mismo resultado. Los registra la [bitácora](bitacora_ia.md).

## 4. Seguridad

- El servidor MCP corre **en local** con los permisos del usuario. No expone nada a la red.
- No se configuró ningún servidor MCP con acceso a Firebase de producción ni a GitHub con un token: los datos reales no quedan al alcance del agente.
- La configuración está versionada para que se pueda revisar en un Pull Request.
