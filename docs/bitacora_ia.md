# Bitácora de uso de IA – Tree Tops

Registro de cómo se usó la inteligencia artificial en el proyecto: qué se le pidió, qué produjo, qué se revisó o corrigió y qué decidió una persona. Los commits hechos con ayuda de la IA llevan la línea `Co-Authored-By: Claude …`, así que se pueden rastrear en `git log`.

> Las partes marcadas con **[COMPLETAR]** las escribe el autor: son su experiencia y su opinión.

## 1. Herramientas y forma de trabajo

| Herramienta | Uso |
|---|---|
| **Claude Code** (extensión de VS Code), modelo Claude Opus 5.5 | Specs, planes, tests, código, pruebas de reglas, BDD, documentación y revisión. Ejecuta comandos (`dart test`, `jaspr build`, emulador) y hace commits. |
| [COMPLETAR: Google Antigravity u otras, si se usaron] | [COMPLETAR] |

**Reglas que sigue la IA** (están versionadas en el repositorio):

- [AGENTS.md](../AGENTS.md): metodología obligatoria **SDD → BDD → TDD**, Clean Architecture, calidad (`verificar.ps1`), accesibilidad, SEO y **"no inventes contenido del lodge"**.
- Skills en `.agents/skills/`: `sdd-spec`, `bdd-acceptance`, `tdd-cycle`, `clean-feature`, `content-lodge` y los oficiales `jaspr-*`.
- **Puntos de control humano:** ninguna spec ni plan pasa a "Aprobada" sin que el autor lo diga, y no se escribe código de producción sin una spec aprobada.

**Ciclo por feature:**

1. La IA redacta la spec en borrador y pregunta lo que no sabe.
2. El autor aprueba la spec.
3. La IA escribe los escenarios BDD y el plan.
4. El autor aprueba el plan.
5. La IA trabaja en ciclos TDD, con un commit en rojo y otro en verde en cada paso.
6. La IA corre `verificar.ps1` y resume qué cambió y qué falta.

## 2. Registro de interacciones

| Fecha | Tarea | Pedido del autor | Qué produjo la IA | Revisión / decisión humana |
|---|---|---|---|---|
| 2026-12-07 | Revisión contra la rúbrica | "Revisa que esté completo y dime qué me falta" (con el PDF de la rúbrica) | Lista de faltantes y problemas: git mal ubicado, sin specs, docs faltantes | El autor pidió empezar por arreglar el repositorio |
| 2026-12-07 | Arreglar el repositorio | "Sí, empieza arreglando" | Diagnóstico: el `.git` estaba en la carpeta personal (`C:\Users\…`); repositorio nuevo en la carpeta del proyecto; arreglo de `setup.ps1` (`254c73d`) | El autor **confirmó** borrar el `.git` de la carpeta personal y la carpeta obsoleta `MOVER-A-MANO` |
| 2026-12-07 | Propuesta y arquitectura | "Sigue con la propuesta", "sigue con la arquitectura" | `docs/propuesta.md` (`4415fea`), `docs/arquitectura.md` (`84ad786`) | El autor indicó que el proyecto es **individual** (`9099980`) |
| 2026-12-07 | Datos de las cabañas | Dio los nombres y precios de las tres cabañas | Preguntó si el precio era total o por noche, la estadía mínima y la ortografía de "Ilaló" | **Decisiones del autor:** total por 5 noches, mínimo 5 noches, "Cabaña Ilaló" |
| 2026-12-07 | Specs 001 a 005 | "Decide tú y usa PENDIENTE, aprueba las specs" | Specs con criterios Dado/Cuando/Entonces y una sección "Decisiones"; el contenido que falta queda como `PENDIENTE` | El autor delegó las decisiones técnicas, pero **no** el contenido del lodge |
| 2026-12-07 | Feature 001 – Inicio | "Sí, empieza con la 001" | Página de inicio con TDD (`2c4a898` … `6fc6ae2`) | — |
| 2026-12-07 | Feature 002 – Cabañas | "Sí, aprueba y empieza el ciclo TDD" | Catálogo, detalle por cabaña, página 404 (`d6af78b` … `94d2366`) | Aprobó el plan |
| 2026-12-07 | Feature 003 – Disponibilidad | "Sí, aprueba y empieza el ciclo TDD" | Calendario `@client`, Firestore por REST y Firebase Emulator en el BDD y el CI (`daeb022` … `045cddf`) | Aprobó el plan |
| 2026-12-07 | Feature 004 – Reserva | Dio la capacidad: Casa del Árbol 4, Casa de Piedra 8, Cabaña Ilaló 3 | Antes de planificar, la IA **detectó** que sin capacidad no se podía cumplir el criterio 4 y propuso dos opciones sin inventar el dato. Después: formulario, reglas de Firestore y sus pruebas (`019e97a` … `fb51190`) | El autor dio el dato real (opción A) |
| 2026-12-07 | Feature 005 – Panel | "Sí, aprueba y empieza el ciclo TDD" | Inicio de sesión, aprobación atómica y pruebas de reglas con visitante, cuenta sin acceso y familia (`321d19a` … `17fabf0`) | Aprobó el plan, incluido el diálogo de confirmación como punto de control humano |
| 2026-12-07 | Documentación de entrega | "¿Qué va en la bitácora de IA?", "redáctala así y continúa" | Este documento y el resto de `docs/` | [COMPLETAR: revisión del autor] |

## 3. Errores de la IA y cómo se detectaron

Esta sección muestra por qué hace falta revisar lo que produce la IA: varios errores los encontraron las pruebas, no la persona ni la propia IA al escribir el código.

| # | Error | Cómo se detectó | Corrección |
|---|---|---|---|
| 1 | **Repositorio git en la carpeta personal** (`C:\Users\…`): cualquier `git add .` habría versionado archivos personales. Venía de la configuración inicial. | Revisión de la IA al comparar con la rúbrica | Repositorio nuevo en la carpeta del proyecto; el autor confirmó el borrado del viejo |
| 2 | **`setup.ps1` copiaba archivos a una ruta equivocada:** `%TEMP%` usaba la ruta corta de Windows (`JOSEIG~1`) y la comparación con la ruta larga fallaba. | Al ejecutar el script | La carpeta temporal pasó a estar dentro del proyecto (`254c73d`) |
| 3 | **Reemplazo automático ciego:** cambiar `/contacto` por `/cabanas` en todo el texto dejó el plan 001 diciendo algo falso ("ContactoPage en /cabanas"). | Revisión de la IA al releer el plan | Corrección a mano; desde entonces, reemplazos puntuales |
| 4 | **Enlace roto por `<base href="/">` de Jaspr:** `href="#disponibilidad"` llevaba a la página de inicio. | **Escenario BDD** de cabañas | Test que fallaba (`49f2467`) y luego el enlace con la ruta completa (`94d2366`) |
| 5 | **Errores en tests escritos por la IA:** una variable `http` que tapaba el prefijo del import; un método `Fecha.constante` que no existe; un fixture sin un campo nuevo. | `dart analyze` y `dart test` | `b10cc28` y commits siguientes |
| 6 | **API de Jaspr inventada:** `OutlineWidth.length(...)` no existe. | Análisis estático | `OutlineWidth(3.px)` |
| 7 | **Un heredoc de bash corrompió una expresión regular** en un step de TypeScript. | Al ejecutar el BDD | Se reemplazó por una comparación sin regex |
| 8 | **Diseño que no se podía probar:** el formulario llamaba `event.preventDefault()` en el `submit`, y eso falla fuera del navegador (`dart test`). | `dart test` (spec 004) | Rediseño: el botón envía con `onClick` y el `submit` solo evita recargar (envío implícito de HTML). Anotado en el plan 004 |
| 9 | **Dependencia vulnerable:** `firebase` 13, agregada para probar las reglas, traía `@grpc/grpc-js` 1.9 con una vulnerabilidad alta. | `npm audit` | `overrides` a la versión 1.14.7; las pruebas de reglas siguen pasando |
| 10 | **Sintaxis inválida de Dart:** un `return` dentro de una expresión `switch`. | `dart format` / compilador | Se reescribió como sentencia `switch` |
| 11 | **El panel mostraba el id de la cabaña en lugar de su nombre:** el conector pasaba `(id) => id` a la vista. | **Auto-revisión** de la IA antes de ejecutar | Mapa de nombres desde el catálogo |
| 12 | **Steps BDD con fallos:** el filtro `has` de Playwright se construyó desde la sección y no desde la página; `irAlMes` pulsaba "Mes siguiente" mientras el calendario cargaba y se pasaba de mes. | Escenarios BDD en rojo y el contexto de error de Playwright (la captura mostraba "enero 2028") | Ambos helpers corregidos. El segundo arreglo también hace más estables los escenarios de la spec 003 |
| 13 | **Riesgo detectado al probar en el emulador:** un segundo envío responde `409 ALREADY_EXISTS`, pero en producción las reglas podrían responder `403` antes. | Prueba manual contra el emulador | Se documentó (plan 004) y `AprobarSolicitud` revisa las noches ante un error inesperado (`f6e6b17`) |

## 4. Decisiones humanas y control

- **Contenido del lodge:** precios, capacidades, nombres y la ortografía "Cabaña Ilaló" los dio el autor. Lo que falta (descripciones, fotos, comodidades, textos de inicio) sigue como `PENDIENTE`: la IA **no lo inventa**, y eso impide publicar hasta tenerlo.
- **Aprobaciones:** cada spec y cada plan esperaron un "sí, aprueba" del autor antes del código.
- **Acciones irreversibles:** borrar el `.git` de la carpeta personal y `MOVER-A-MANO` se hizo después de que el autor confirmara. En un momento, el control de seguridad de la herramienta **bloqueó** un comando de borrado con rutas en variables. La IA no lo evadió: hizo el trabajo de otra forma y dejó la carpeta vacía para que el autor la borre.
- **Datos personales:** las pruebas y la demo usan solo datos ficticios (`@ejemplo.test`) en Firebase Emulator. Las contraseñas de `features/datos/panel.json` solo existen en el emulador.
- **Riesgos aceptados** (ver [seguridad.md](seguridad.md)): la vulnerabilidad de `tar` en las herramientas de desarrollo, la posibilidad de spam sin App Check y la sesión del panel de una hora.
- **Control humano dentro del producto:** ninguna reserva se confirma sola. La familia aprueba cada una en el panel, después de un diálogo de confirmación (spec 005).

## 5. Métricas

| Métrica | Valor (al cerrar la spec 005) |
|---|---|
| Specs aprobadas e implementadas | 5 |
| Tests de Dart (unitarios y de componentes) | 218 |
| Pruebas de reglas de Firestore | 38 |
| Escenarios BDD | 46 |
| Commits en rojo (`test:` … `(rojo)`) antes de cada implementación | todos los ciclos TDD |
| Errores de la IA registrados arriba | 13 |

## 6. Reflexión del autor

- ¿Dónde ayudó más la IA? [COMPLETAR]
- ¿Dónde hubo que corregirla o frenarla? [COMPLETAR]
- ¿Qué aprendiste sobre trabajar con IA (specs, revisión, pruebas)? [COMPLETAR]
- ¿Qué harías distinto la próxima vez? [COMPLETAR]
