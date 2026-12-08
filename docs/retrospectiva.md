# Retrospectiva – Tree Tops

Cierre del MVP (specs 001 a 005), 2026-12-07, actualizado con las specs 006 a 010 y el bloque avanzado. Proyecto individual, desarrollado con un agente de IA ([bitácora](bitacora_ia.md)).

## 1. Qué se entregó

| Objetivo de la [propuesta](propuesta.md) | Resultado |
|---|---|
| Que un visitante entienda qué es Tree Tops y vea las cabañas | Inicio, catálogo y detalle por cabaña (specs 001 y 002), con SEO y accesibilidad |
| Ver la disponibilidad real sin llamar a la familia | Calendario accesible por cabaña, leído de Firestore (003) |
| Pedir una reserva sin crear una cuenta | Formulario validado en el dominio y en las reglas de Firestore, idempotente ante un doble envío (004) |
| Que la familia decida y que nunca haya *overbooking* | Panel con inicio de sesión; aprobar es un commit atómico que ocupa las noches o falla entero (005) |
| Una presentación que invite a reservar | Portada con las fotos reales de las cabañas que rotan (con pausa y "reducir movimiento"), tema oscuro, logo (006) y pulido visual (009) |
| No duplicar el trabajo con Airbnb | Los calendarios de Airbnb se copian a la web cada hora por GitHub Actions, con los enlaces secretos en Secrets (007); el calendario lleva a reservar en Airbnb con las fechas puestas, o a pedirlo a la familia (008) |
| Saber dónde queda | Sector aproximado (Alangasí) y enlace al mapa en cada cabaña (010) |
| Calidad verificable | 301 tests de Dart, 41 pruebas de reglas, 87 escenarios BDD y 6 pruebas de los hooks; CI en GitHub Actions; cobertura de dominio 93 % y datos 97 % ([cobertura](cobertura.md)) |
| Bloque avanzado | Hooks de calidad y seguridad del agente, con evidencia ([hooks](hooks.md)) |

**Lo que no se cumplió:** el sitio **no está publicado** (falta crear el proyecto de Firebase de producción y cargar los Secrets). El contenido de las cabañas ya es real; falta solo la frase del lodge.

## 2. Qué funcionó bien

1. **Escribir la spec antes del código.** Las preguntas aparecieron antes de programar, no después. El caso más claro: al planificar la spec 004 se vio que sin la **capacidad** de cada cabaña no se podía cumplir un criterio de aceptación. Se pidió el dato en vez de inventarlo.
2. **TDD con commits en rojo y en verde.** El historial muestra cada paso, y los tests encontraron errores que nadie había visto al escribir el código (ver la bitácora, errores 4, 5, 8 y 12).
3. **Clean Architecture con el dominio en Dart puro.** Las reglas de negocio (estadía mínima, capacidad, noches ocupadas, conflictos) se prueban en milisegundos, sin navegador ni Firebase. Cambiar de `Map` a `batchGet` o agregar la autenticación no tocó el dominio.
4. **Reglas de Firestore tratadas como código.** Tienen pruebas, incluidos los intentos maliciosos. Así un sitio estático tiene garantías de backend sin pagar uno ([investigación](investigacion.md)).
5. **Firebase Emulator con un proyecto `demo-`.** Las pruebas son repetibles y nunca usan datos reales ni producción.
6. **Reglas para el agente versionadas** (`AGENTS.md` y skills). La IA siguió el mismo proceso en las diez features y se detuvo en cada punto de aprobación.
7. **Secretos fuera del código desde el diseño** (spec 007). Las URLs iCal nunca pasan por el navegador: se decidió sincronizar en GitHub Actions y no en el sitio, y un escenario BDD lo comprueba en el build.
8. **Accesibilidad automática en todas las páginas** (axe en el BDD). Encontró un problema real que la revisión a ojo no vio: los días ocupados del calendario se anunciaban distinto de lo que se ve (spec 009, criterio 4).

## 3. Qué costó o salió mal

1. **El arranque del repositorio.** El `.git` estaba en la carpeta personal y `setup.ps1` fallaba con las rutas cortas de Windows. Se perdió tiempo antes de la primera feature.
2. **Ramas apiladas.** Cada feature salió de la anterior porque todo se trabajó en local, sin GitHub. Por eso los PR se revisan y se fusionan en orden (001 → 005). Lo ideal era subir y fusionar cada feature al terminarla.
3. **Contenido del lodge pedido tarde.** Precios y capacidades llegaron durante el desarrollo, y el resto sigue pendiente. Tendría que haberse pedido a la familia en la semana de la propuesta.
4. **APIs inventadas por la IA** (Jaspr, Playwright) y diferencias entre el VM de Dart y el navegador (`preventDefault`). Las detectó el análisis estático o los tests, pero obligaron a rehacer trabajo.
5. **Pruebas BDD frágiles por tiempos de carga** (el calendario se adelantaba de mes). Se resolvió esperando estados visibles en vez de hacer clics seguidos.
6. **El agente perdía las barras invertidas (`\`) al escribir archivos con heredocs de bash en Windows.** Rompió una expresión regular y un escape `\u00A0` (ver bitácora). Se pasó a escribir los scripts en archivos.
7. **La pila de PRs creció a 13 sin fusionar.** Al revisar la entrega contra las indicaciones, `main` solo tenía el esqueleto. Lo correcto era fusionar cada PR al terminar su feature.
8. **Lo que el emulador no muestra:** el orden entre reglas y precondiciones puede ser distinto en producción. Se cubrió con una verificación extra en el código, pero no se pudo probar contra Firebase real.

## 4. Aprendizajes

- **La IA acelera, pero las pruebas son las que hacen confiable lo que produce.** Sin tests, varios de los errores registrados habrían llegado al sitio.
- **Los puntos de control humano tienen que estar escritos** (spec aprobada, plan aprobado, confirmación antes de borrar), no depender de acordarse.
- **"No inventar contenido" es un requisito, no una cortesía.** Un `PENDIENTE` visible es mejor que un texto plausible pero falso.
- **En un sitio sin backend, la seguridad vive en las reglas de la base de datos.** La validación en la interfaz es solo para la experiencia de uso.
- **Probar el caso negativo vale más que el positivo:** la mayoría de las pruebas de reglas verifican lo que **no** debe poder hacerse.

## 5. Si se empezara de nuevo

1. Crear el repositorio en GitHub, proteger `main` y abrir un PR por feature **desde el primer día**.
2. Pedir a la familia todo el contenido (textos, fotos, capacidades y precios) junto con la propuesta.
3. Agregar desde el inicio un smoke test de Playwright para cada componente `@client`.
4. Medir la cobertura en el CI desde la spec 001, no al final.

## 6. Próximos pasos

| Prioridad | Tarea |
|---|---|
| Alta | Frase del lodge en `content/home.json` (último `PENDIENTE`) |
| Alta | Proyecto de Firebase de producción, Secrets de la sincronización con Airbnb y publicación en Firebase Hosting ([despliegue.md](despliegue.md)) |
| Alta | Checklist de [seguridad.md](seguridad.md): reglas desplegadas, cuentas de la familia, clave restringida por dominio |
| Media | Aviso por correo a la familia cuando llega una solicitud (requiere Cloud Functions o un servicio externo) |
| Media | Firebase App Check contra el spam de solicitudes |
| Baja | Cancelar reservas aprobadas desde el panel; versión en inglés |
