# Bloque avanzado: hooks de calidad y seguridad

Opción elegida de la sección 4.2 de las indicaciones: **"Hooks de calidad o seguridad"** (semanas 7, 8 y 13). Son hooks de **Claude Code** que corren solos, sin que el agente tenga que acordarse:

| Hook | Evento | Qué hace | Si falla |
|---|---|---|---|
| [`scripts/hooks/calidad.mjs`](../scripts/hooks/calidad.mjs) | `PostToolUse` en `Edit` y `Write` | Después de editar un `.dart`, corre `dart format` y `dart analyze` sobre ese archivo | Sale con código 2: el agente recibe los errores del analizador al instante y tiene que corregirlos antes de seguir |
| [`scripts/hooks/proteger.mjs`](../scripts/hooks/proteger.mjs) | `PreToolUse` en `Bash` y `PowerShell` | Revisa el comando antes de ejecutarlo | Sale con código 2: Claude Code **cancela** el comando y le muestra el motivo al agente |

La configuración está versionada en [`.claude/settings.json`](../.claude/settings.json), así que cualquiera que abra el proyecto con Claude Code tiene los mismos hooks.

## Qué bloquea `proteger.mjs`

Las reglas están en [`scripts/hooks/reglas.mjs`](../scripts/hooks/reglas.mjs) (funciones puras) y vienen de `AGENTS.md` y de `docs/seguridad.md`:

| Regla | Por qué |
|---|---|
| `git push` a `main` | `main` solo cambia por pull request con el CI en verde (AGENTS.md). La protección de GitHub también lo impide; el hook lo frena antes, en la máquina |
| `git push --force` / `-f` | Reescribir el historial borra la trazabilidad que pide la evaluación |
| `rm -rf`, `Remove-Item -Recurse` | AGENTS.md: no borrar archivos sin confirmación del autor |
| Leer o copiar `.env` (no `.env.example`) | `.env` tiene las URLs **secretas** del calendario de Airbnb (spec 007). El agente no las necesita y no deben terminar en un log ni en un commit |

## Pruebas automáticas

[`scripts/hooks/reglas.test.mjs`](../scripts/hooks/reglas.test.mjs): 6 pruebas con `node --test` que verifican lo que se bloquea y también lo que **no** (por ejemplo, el push a una rama de feature o `cat .env.example`). Corren con `npm run hooks:test`, en `scripts/verificar.ps1` y en el CI (paso "Reglas de los hooks del agente").

## Evidencia de que funcionan (2026-12-07, en una sesión real de Claude Code)

**1. El hook de seguridad bloqueó un push a `main`.** Para probarlo, el agente ejecutó `git push --dry-run origin main`. Claude Code no lo ejecutó:

```text
PreToolUse:Bash hook error: [node scripts/hooks/proteger.mjs]:
Bloqueado por el hook proteger.mjs: No se hace push directo a main: solo por pull request con el CI en verde (AGENTS.md).
```

**2. El hook de calidad detectó un error de tipos en el momento.** El agente creó un archivo de prueba con `int numero = 'texto';`. Justo después de la edición:

```text
PostToolUse:Edit hook blocking error from command: "node scripts/hooks/calidad.mjs":
dart analyze encontró problemas en ...\lib\_prueba_hook.dart:
  error - _prueba_hook.dart:2:16 - A value of type 'String' can't be assigned to a variable of type 'int'. - invalid_assignment
```

**3. El hook de calidad formateó el código solo.** El agente escribió `int prueba(  ) {` y `final numero=2;` con sangría incorrecta. Después del hook, el archivo quedó así (y Claude Code avisó: "PostToolUse hook modified … after your edit (likely a formatter)"):

```dart
int prueba() {
  final numero = 2;
  return numero + 2;
}
```

El archivo de prueba se borró después.

## Lo que el propio hook enseñó (errores encontrados al construirlo)

Al probar los hooks en vivo aparecieron tres errores que las pruebas unitarias no veían. Están también en la [bitácora](bitacora_ia.md):

1. **La ruta con espacios se partía.** La primera versión ejecutaba `dart` con `shell: true` y pasaba la ruta como argumento suelto; en `C:\Users\Jose Ignacio\...` el shell la cortó en `c:\Users\Jose` ("Directory or file doesn't exist").
2. **Sin shell, `dart` no arrancaba.** En Windows, `dart` del SDK de Flutter es `dart.bat`, y Node no ejecuta archivos `.bat` sin shell (`ENOENT`). El hook informaba "undefinedundefined". La versión final usa shell con la ruta entre comillas, rechaza rutas con comillas e informa si `dart` no se pudo ejecutar.
3. **Falso positivo con `--fatal-infos`.** La primera ejecución de `dart analyze` a veces muestra avisos viejos del plugin de lints de Jaspr (`styles_ordering`) que desaparecen al repetir. Con `--fatal-infos`, el hook bloqueaba ediciones correctas. Ahora bloquea solo con errores y advertencias; el CI sigue exigiendo `dart analyze` limpio.

## Comparación: con y sin hooks

| Sin hooks (specs 001–009) | Con hooks |
|---|---|
| Los errores de formato y de análisis aparecían al final, en `verificar.ps1` o en el CI, varias ediciones después | Aparecen en la misma edición, cuando el agente todavía tiene el contexto |
| Las reglas "no push a main", "no borrar sin confirmar" y "no tocar `.env`" dependían de que el agente leyera y respetara AGENTS.md | Se cumplen aunque el agente se equivoque: el comando no llega a ejecutarse |

## Límites

- Los hooks solo funcionan con Claude Code. Con otro agente (por ejemplo Antigravity) siguen valiendo AGENTS.md, la protección de `main` en GitHub y el CI.
- **Falsos positivos a propósito:** la regla de `.env` mira el texto del comando, no qué archivo se abre. Durante el cierre bloqueó `grep -n "claude\|\.env" .gitignore` (que solo buscaba en `.gitignore`). Se prefirió así: es más seguro bloquear de más y reformular el comando que dejar pasar una lectura del archivo con secretos. Lo mismo pasó con la regla de borrados: bloqueó el comando que abría este mismo PR porque la descripción **mencionaba** el comando de borrado recursivo como texto; se reescribió la descripción ("borrados recursivos").
- `proteger.mjs` revisa el texto del comando: un comando muy rebuscado (una variable que arma `main`) podría pasar. Es una red de seguridad, no la única barrera; la protección de la rama en GitHub sigue activa.
