# Bitácora de uso de IA – Tree Tops

Registro de cómo se usó la inteligencia artificial en el proyecto: qué se le pidió, qué produjo, qué se revisó o corrigió y qué decidió una persona. Los commits hechos con ayuda de la IA llevan la línea `Co-Authored-By: Claude …`, así que se pueden rastrear en `git log`.

> La sección 6 (reflexión) la escribió el autor: es su experiencia y su opinión.

## 1. Herramientas y forma de trabajo

| Herramienta | Uso |
|---|---|
| **Claude Code** (extensión de VS Code), modelo Claude Opus 5.5 | Specs, planes, tests, código, pruebas de reglas, BDD, documentación y revisión. Ejecuta comandos (`dart test`, `jaspr build`, emulador) y hace commits. |
| _Ninguna otra_ | El autor usó **solo Claude Code**. La carpeta `.agents/` (skills, el workflow `nueva-feature.md` y `mcp_config.json`) viene del andamiaje inicial (`25550f8`): Claude Code lee los skills porque `AGENTS.md` lo indica, pero el workflow no se usó. El servidor MCP de Dart se conectó a Claude Code al cierre, con `.mcp.json` ([mcp.md](mcp.md)). |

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
| 2026-12-01 | Revisión contra la rúbrica | "Revisa que esté completo y dime qué me falta" (con el PDF de la rúbrica) | Lista de faltantes y problemas: git mal ubicado, sin specs, docs faltantes | El autor pidió empezar por arreglar el repositorio |
| 2026-12-01 | Arreglar el repositorio | "Sí, empieza arreglando" | Diagnóstico: el `.git` estaba en la carpeta personal (`C:\Users\…`); repositorio nuevo en la carpeta del proyecto; arreglo de `setup.ps1` (`254c73d`) | El autor **confirmó** borrar el `.git` de la carpeta personal y la carpeta obsoleta `MOVER-A-MANO` |
| 2026-12-01 | Propuesta y arquitectura | "Sigue con la propuesta", "sigue con la arquitectura" | `docs/propuesta.md` (`4415fea`), `docs/arquitectura.md` (`84ad786`) | El autor indicó que el proyecto es **individual** (`9099980`) |
| 2026-12-01 | Datos de las cabañas | Dio los nombres y precios de las tres cabañas | Preguntó si el precio era total o por noche, la estadía mínima y la ortografía de "Ilaló" | **Decisiones del autor:** total por 5 noches, mínimo 5 noches, "Cabaña Ilaló" |
| 2026-12-01 | Specs 001 a 005 | "Decide tú y usa PENDIENTE, aprueba las specs" | Specs con criterios Dado/Cuando/Entonces y una sección "Decisiones"; el contenido que falta queda como `PENDIENTE` | El autor delegó las decisiones técnicas, pero **no** el contenido del lodge |
| 2026-12-03 | Feature 001 – Inicio | "Sí, empieza con la 001" | Página de inicio con TDD (`2c4a898` … `6fc6ae2`) | — |
| 2026-12-03 | Feature 002 – Cabañas | "Sí, aprueba y empieza el ciclo TDD" | Catálogo, detalle por cabaña, página 404 (`d6af78b` … `94d2366`) | Aprobó el plan |
| 2026-12-03 | Feature 003 – Disponibilidad | "Sí, aprueba y empieza el ciclo TDD" | Calendario `@client`, Firestore por REST y Firebase Emulator en el BDD y el CI (`daeb022` … `045cddf`) | Aprobó el plan |
| 2026-12-03 | Feature 004 – Reserva | Dio la capacidad: Casa del Árbol 4, Casa de Piedra 8, Cabaña Ilaló 3 | Antes de planificar, la IA **detectó** que sin capacidad no se podía cumplir el criterio 4 y propuso dos opciones sin inventar el dato. Después: formulario, reglas de Firestore y sus pruebas (`019e97a` … `fb51190`) | El autor dio el dato real (opción A) |
| 2026-12-03 | Feature 005 – Panel | "Sí, aprueba y empieza el ciclo TDD" | Inicio de sesión, aprobación atómica y pruebas de reglas con visitante, cuenta sin acceso y familia (`321d19a` … `17fabf0`) | Aprobó el plan, incluido el diálogo de confirmación como punto de control humano |
| 2026-12-06 | Spec 006 – Presentación | Dio las descripciones, fotos y comodidades reales de las tres cabañas y el logo provisional; "borra las fotos provisionales y no hagas merge todavía" | Portada con las fotos que rotan y botón de pausa, tema oscuro, logo en el encabezado, el pie y la pestaña (PR #9) | El autor **eligió la portada "A"** entre capturas de dos opciones, y decidió **no fusionar** todavía |
| 2026-12-07 | Spec 007 – Calendarios de Airbnb | Dio las URLs secretas del calendario: "No la pongas en el frontend, porque cualquiera con ese link puede ver tus fechas ocupadas" | Propuso dónde guardarlas; sincronización por GitHub Actions + Secrets, solo de Airbnb hacia la web (PR #10) | **Decisiones del autor:** "GitHub Actions + Secrets" y "Solo Airbnb → web" |
| 2026-12-07 | Spec 008 – Reservar en Airbnb | "Al darle al botón de continuar con la reserva te lleve al Airbnb" (con los enlaces de cada cabaña) | Enlace a Airbnb con las fechas puestas y la solicitud directa como alternativa (PR #11) | **Decisiones del autor:** Airbnb como opción principal y en pestaña nueva |
| 2026-12-07 | Spec 009 – Pulido visual | "No quiero que cambies nada de lo funcional, solo lo estético… bordes redondeados y comodidad" | Solo CSS, más escenarios de accesibilidad y de celular en las páginas que no los tenían (PR #12) | El autor aprobó el arreglo de accesibilidad del calendario ("sí, arregla lo del calendario"), el único cambio no estético |
| 2026-12-07 | Spec 010 – Ubicación | "Agrega la ubicación… por lo menos aproximada… en el sector de Alangasí, en las tres cabañas" | Sección "Ubicación" con enlace de búsqueda a Google Maps, sin dirección exacta ni mapa incrustado (PR #13) | El autor dio el sector; la IA no inventó coordenadas ni una dirección |
| 2026-12-07 | Bloque avanzado – Hooks | (parte de "arregla lo que falta") | Hooks de Claude Code de calidad y de seguridad, con pruebas y evidencia ([hooks.md](hooks.md)) | — |
| 2026-12-08 | Servidor MCP de Dart | "Sí, conecta el servidor MCP de Dart", "usa el MCP" | `.mcp.json`; con el servidor: análisis del proyecto, dependencias desactualizadas, versión de Jaspr en pub.dev y la firma real de `OutlineWidth` (el error 6) ([mcp.md](mcp.md)) | **El autor aprobó** el servidor en Claude Code; la IA no puede hacerlo sola. Las dependencias de desarrollo desactualizadas **no** se actualizaron |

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
| 14 | **Escape roto y publicado:** al usar `sed` para cambiar `'\u00A0↗'` (flecha del enlace a Airbnb), el escape quedó mal y se subió al PR. | Revisión de la IA al releer el diff | Commit de corrección; desde entonces el escape se escribe con un script |
| 15 | **Selectores CSS con coma anidados:** en Jaspr, `css('.a, .b', [...])` solo antepone el padre al primer selector, y los estilos no se aplicaban al segundo. | Revisión visual de las capturas | Un selector por regla |
| 16 | **Archivo generado desactualizado:** `main.server.options.dart` seguía registrando los estilos de `DatosRapidos`, un componente ya borrado. | `jaspr build` | Se quitó la línea; el build lo confirma |
| 17 | **Tests que contaban de más:** al agregar el logo, los tests de la portada contaban todas las imágenes (el logo también). | `dart test` | Los tests se limitan a `.portada-fotos` |
| 18 | **El pulido visual rompió el celular:** el relleno de las tarjetas nuevas hizo que el calendario no entrara en 375 px. | **Escenario BDD** de la spec 009 ("no hay desplazamiento horizontal") | Relleno con `clamp()`, cabecera que se acomoda y días que se achican (`minmax(0, 1fr)`) |
| 19 | **Capturas con colores a medias:** una transición CSS nueva en los botones hacía que la captura tomara el día seleccionado a mitad del cambio de color. | Revisión de las capturas de `evidencias/` | Se quitó la transición de los botones |
| 20 | **Problema de accesibilidad previo (spec 003):** los días ocupados se veían "10 Ocupada" pero se anunciaban "10 de enero de 2027, ocupada" (WCAG 2.5.3). Tenía **dos causas**; la segunda ("10Ocupada" sin espacio) solo apareció con el escenario nuevo. | axe en un escenario BDD con noches ocupadas | Etiqueta "10 ocupada, enero de 2027" y un espacio entre el número y "Ocupada" (spec 009, criterio 4) |
| 21 | **Texto inventado:** la primera versión de la sección "Ubicación" decía que la dirección exacta se comparte al confirmar la reserva. Es una política de la familia que nadie dio. | Auto-revisión de la IA (regla "no inventes contenido") | "Se muestra el sector, no la dirección exacta" |
| 22 | **Las barras invertidas se perdían** al escribir archivos con heredocs de bash en Windows: una expresión regular de los hooks quedó mal y bloqueaba casi todos los comandos. | Pruebas unitarias de los hooks (4 de 6 en rojo) | Las ediciones con `\` se hacen con la herramienta de edición o desde un archivo |
| 23 | **El hook de calidad fallaba en esta máquina:** con shell, la ruta con espacios ("Jose Ignacio") se partía; sin shell, `dart.bat` no arrancaba; con `--fatal-infos`, bloqueaba por avisos viejos del analizador. | Prueba en vivo del hook ([hooks.md](hooks.md)) | Shell con la ruta entre comillas, sin `--fatal-infos`, y aviso claro si `dart` no arranca |

## 4. Decisiones humanas y control

- **Contenido del lodge:** precios, capacidades, nombres, la ortografía "Cabaña Ilaló", descripciones, fotos, comodidades, enlaces de Airbnb y el sector (Alangasí) los dio el autor. La frase del lodge sigue como `PENDIENTE`: la IA **no la inventa**.
- **Secretos:** el autor entregó las URLs iCal de Airbnb en el chat. La IA las guardó solo en el `.env` local (ignorado por git) y explicó cómo cargarlas en GitHub Secrets; no aparecen en el código, en los commits ni en los PR.
- **Fusiones:** el autor pidió no fusionar los PR mientras revisaba; la IA esperó su instrucción.
- **Aprobaciones:** cada spec y cada plan esperaron un "sí, aprueba" del autor antes del código.
- **Acciones irreversibles:** borrar el `.git` de la carpeta personal y `MOVER-A-MANO` se hizo después de que el autor confirmara. En un momento, el control de seguridad de la herramienta **bloqueó** un comando de borrado con rutas en variables. La IA no lo evadió: hizo el trabajo de otra forma y dejó la carpeta vacía para que el autor la borre.
- **Datos personales:** las pruebas y la demo usan solo datos ficticios (`@ejemplo.test`) en Firebase Emulator. Las contraseñas de `features/datos/panel.json` solo existen en el emulador.
- **Riesgos aceptados** (ver [seguridad.md](seguridad.md)): la vulnerabilidad de `tar` en las herramientas de desarrollo, la posibilidad de spam sin App Check y la sesión del panel de una hora.
- **Control humano dentro del producto:** ninguna reserva se confirma sola. La familia aprueba cada una en el panel, después de un diálogo de confirmación (spec 005).

## 5. Métricas

| Métrica | Spec 005 | Al cierre (spec 010) |
|---|---|---|
| Specs aprobadas e implementadas | 5 | 10 |
| Tests de Dart (unitarios y de componentes) | 218 | 301 |
| Pruebas de reglas de Firestore | 38 | 41 |
| Escenarios BDD (ejecuciones) | 46 | 87 |
| Pruebas de los hooks del agente | — | 6 |
| Commits en rojo antes de cada implementación | todos los ciclos TDD | todos los ciclos TDD |
| Errores de la IA registrados arriba | 13 | 23 |

## 6. Reflexión del autor

- ¿Dónde ayudó más la IA? 
- La IA ayudó especialmente en el apartado visual y funcional de la aplicación asi como en preguntas que yo tenía sobre coo mejorar el funcionamiento de la misma. Entre las preguntas me costó principalmente conectar los calendarios de las tres y asegurar que se pudieran reservar de manera correcta. 
  
- ¿Dónde hubo que corregirla o frenarla? 
- Hubo que corregirla o frenarla en momentos en los que no sabía donde poner información importante que no se debeía poner de entre el código ni en el front. Por ejemplo con las APIs de los calendarios donde estas se guardaron en un inicio dentro de una carpeta cualquiera dentro del proyecto y hubo que cambiarla de lugar al Github secrets.
 
- ¿Qué aprendiste sobre trabajar con IA (specs, revisión, pruebas)? 
- Aprendí que trabaja rápido y es efectivo siempre y cuando tengas bien explicados los elementos de la metodología que se esté utilizando. Los skills trabajan bien si tienen una buena descripción y todo sigue un cierto orden que hace que funcione correctamente.

- ¿Qué harías distinto la próxima vez? 
- Creo que hubiera hecho las specs mas detalla y claras desde el inicio para evitar tener que corregirla tanto. Tambien pude haber explicado de mejor manera la interfáz que quería porque es de lo que más se demoró el agente y tuve que cambiarlo varias veces.

## 7. Resumen: requisitos de la rúbrica y cómo se cumplieron

| Requisito | Para qué | Cómo se usó |
|---|---|---|
| **MCP de Dart** | Que la IA consulte el código y las versiones reales en vez de inventarlas | Conectado con `.mcp.json`. Con él: análisis del proyecto sin errores (`analyze_files`), revisión de dependencias (`pub outdated`), versión de Jaspr en pub.dev (0.23.5) y la firma real de `OutlineWidth`, una función que la IA había inventado antes (error 6) |
| **MCP de VS Code** | Que la IA vea los errores del editor al instante | Le entregó al agente los errores de tipos del editor (`getDiagnostics`) mientras programaba |
| **AGENTS.md** | Las reglas fijas del agente | Metodología, arquitectura, calidad y "no inventar contenido del lodge" |
| **Skills** (`.agents/skills/`) | Instrucciones por tarea | `sdd-spec`, `bdd-acceptance`, `tdd-cycle` y los de Jaspr guiaron cada spec, sus escenarios y sus pruebas |
| **SDD** | Definir antes de programar | 10 specs aprobadas por el autor en `specs/` antes de escribir código |
| **BDD** | Probar lo que pide la spec, como usuario | 87 escenarios en español (`features/*.feature`) con Playwright, que además revisan la accesibilidad con axe |
| **TDD** | Código probado desde el inicio | Primero la prueba que falla, después el código: 301 pruebas de Dart |
| **Hooks** (bloque avanzado) | Controles automáticos sobre el agente | Uno formatea y analiza cada archivo Dart que la IA edita; otro bloquea los push a `main`, los force push, los borrados de carpetas y la lectura de `.env` ([hooks.md](hooks.md)) |
| **CI** (GitHub Actions) | Que nada roto llegue a `main` | Cada PR corre formato, análisis, pruebas, build, BDD y reglas; `main` está protegida |
| **Seguridad** | Proteger datos y secretos | Reglas de Firestore con 41 pruebas; las URLs de Airbnb solo en GitHub Secrets; modelo de amenazas y `npm audit` documentados ([seguridad.md](seguridad.md)) |
| **Firebase** | Base de datos, cuentas y publicación | Emulador local para las pruebas. El proyecto real está creado pero sin publicar, por decisión del autor (el sitio sigue en etapa de demo) |
| **Bitácora de IA** | Mostrar qué hizo la IA y qué decidió el autor | Este documento: sesiones, 23 errores de la IA y cómo se detectaron, y la reflexión del autor |
| **Release v1.0** | La versión de entrega | La etiqueta `v1.0` con el sitio compilado adjunto en `.zip` |
