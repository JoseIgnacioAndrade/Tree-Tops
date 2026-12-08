# Plan 004 – Solicitud de reserva

- **Estado:** Aprobado
- Parte de la spec 003: `/reservar` recibe `?cabana=&llegada=&salida=` desde "Continuar con la reserva". Reutiliza `Fecha`, `RangoFechas`, `Result`, `FirestoreRestClient`, `DisponibilidadRepository` y `di_cliente.dart`.
- Es el **flujo principal** del MVP y la primera feature que **escribe** en Firestore.

## Capacidad de las cabañas (decidido: opción A)

La familia dio la capacidad de cada cabaña: **Casa del Árbol 4, Casa de Piedra 8 y Cabaña Ilaló 3** huéspedes. Se guarda en `content/cabanas.json` y el dominio valida el criterio 4 con ese dato. Las reglas aplican además un tope general de 20 huéspedes, como protección contra abusos.

## Cómo se guarda una solicitud (decisiones técnicas)

| Tema | Decisión | Por qué |
|---|---|---|
| Endpoint | `documents:commit` con una sola escritura: `update` de `reservas/{id}` + `currentDocument.exists = false` + `updateTransforms: creadaEn = REQUEST_TIME` | La precondición impide sobrescribir una solicitud, y `creadaEn` la pone el **servidor**: el navegador no puede falsearla. |
| Id | Lo genera el navegador al abrir el formulario (20 caracteres con `Random.secure()`) | **Doble clic o reintento = la misma solicitud**: la segunda escritura falla por la precondición (`FAILED_PRECONDITION`) y se trata como "ya enviada". Esto cumple el criterio 6 aunque el botón falle. |
| Datos | `cabanaId`, `llegada`, `salida` (texto `AAAA-MM-DD`), `huespedes`, `nombre`, `correo`, `telefono`, `mensaje` (texto, puede ir vacío), `estado: "pendiente"`, `creadaEn` | Solo lo necesario (datos mínimos). |
| Fechas ocupadas (criterio 8) | Antes de escribir, `SolicitarReserva` consulta `ocupacion` para esas noches (reutiliza `DisponibilidadRepository`) | Es un aviso al huésped; la garantía real contra el *overbooking* está en la aprobación (spec 005). |

## Reglas de Firestore (`reservas`)

Un visitante solo puede **crear**, nunca leer ni actualizar. Al crear, se exige:
- exactamente los campos permitidos (`keys().hasOnly(...)` y `hasAll(...)`);
- `estado == 'pendiente'` y `creadaEn == request.time`;
- `cabanaId` con formato de slug; `llegada` y `salida` que cumplan `^\d{4}-\d{2}-\d{2}$`, con **salida − llegada ≥ 5 días** (se convierten con `timestamp.date(...)` a partir de `split('-')`);
- `huespedes` entero entre 1 y 20; `nombre` de 1 a 80 caracteres; `mensaje` ≤ 500; `correo` ≤ 120 y `telefono` ≤ 20, **al menos uno no vacío**.

La capacidad exacta de cada cabaña la valida el dominio. Las reglas no la conocen, porque las cabañas viven en `content/` y no en Firestore. Lo mismo pasa con el formato fino del correo: las reglas solo limitan el tamaño. Ambas cosas se documentan en `docs/seguridad.md` como límites conocidos.

**Pruebas de las reglas (nuevo):** `firestore-tests/reglas.test.mjs` con `@firebase/rules-unit-testing` 6.0.0 y `node --test`, contra el emulador. Prueban que un visitante puede crear una solicitud válida y que **no** puede: leer solicitudes, actualizarlas, crearla con `estado: 'aprobada'`, con campos extra, con 3 noches, con 0 o 21 huéspedes, sin contacto, ni escribir en `ocupacion`. Script `npm run reglas`, que corre en `verificar.ps1` y en el CI. Es también un buen tema para `docs/investigacion.md`.

## Domain (`lib/features/reservas/domain/`)

| Tipo | Nombre | Responsabilidad |
|---|---|---|
| Entidad | `SolicitudReserva` | `id`, `cabanaId`, `rango` (`RangoFechas`), `huespedes`, `nombre`, `correo?`, `telefono?`, `mensaje?` |
| Enum | `CampoReserva` | `nombre`, `correo`, `telefono`, `huespedes`, `mensaje` |
| Caso de uso | `ValidarSolicitud` | Devuelve un `Map<CampoReserva, String>` con los errores: nombre obligatorio (≤ 80), correo **o** teléfono (al menos uno), formato del correo, teléfono `^\+?[0-9 ]{7,20}$`, huéspedes entre 1 y la capacidad, mensaje ≤ 500. Los textos van recortados (`trim`). |
| Interfaz | `ReservaRepository` | `Future<Result<void>> crear(SolicitudReserva)` |
| Fallos | `FechasNoDisponibles`, `DatosInvalidos(errores)` | Se suman a `FalloApp` |
| Caso de uso | `SolicitarReserva` | Valida → consulta las noches → crea. Devuelve `Result<void>`. |
| Value object | `ParametrosReserva` | Interpreta `?cabana=&llegada=&salida=` con el catálogo: cabaña inexistente, fechas inválidas o pasadas, o menos noches que el mínimo → **inválidos** (criterio 9). |

## Data

- `FirestoreRestClient.crearDocumento(ruta, campos, {marcaDeTiempoServidor})` → `Result<void>`. Usa `documents:commit` con la precondición; `FAILED_PRECONDITION` (409/400 con ese estado) se considera **ya creado** (`Exito`).
- `ReservaRepositoryFirestore`: convierte `SolicitudReserva` a campos de Firestore.
- Pruebas con `MockClient`: el cuerpo exacto del `commit`, el éxito, el documento existente, un 403 (las reglas rechazan → `ErrorInesperado`), un error de red y un *timeout*.

## Presentation (`lib/features/reservas/presentation/`)

| Pieza | Tipo | Responsabilidad |
|---|---|---|
| `ReservarPage` | Página `/reservar` (servidor) | `h1` "Solicitar reserva", `Document.head` con `robots: noindex`, y `FormularioReserva` con un **resumen del catálogo** en JSON (id, nombre, capacidad, precio, estadía mínima) como parámetro. |
| `FormularioReservaViewModel` | Dart puro | Estados `sealed`: `SinParametros` (criterio 9), `Editando(valores, errores, mensaje?)`, `Enviando(valores)`, `Enviada(resumen)`. Acciones: `cambiar(campo, valor)`, `enviar()`. Si falla la red, vuelve a `Editando` **con los mismos valores** y el mensaje del criterio 7; si las fechas están ocupadas, muestra el mensaje y el enlace del criterio 8. |
| `FormularioReservaView` | Componente puro | El resumen (cabaña, "5 noches: del … al …", "$405 por 5 noches" y "La familia te confirmará el precio total" si son más de 5 noches); campos con `<label for>`; errores junto a cada campo con `aria-describedby` y `aria-invalid`; el botón "Enviar solicitud" / "Enviando…" (desactivado mientras envía); la confirmación "¡Solicitud enviada!". |
| `FormularioReserva` | **`@client`** | Lee los parámetros de `window.location`, crea el ViewModel con `di_cliente.dart` y **mueve el foco al primer campo con error** después de un envío inválido (criterio 2). |

El resumen del catálogo viaja como **un solo `String` JSON** porque los parámetros de un `@client` se serializan en el HTML; así no hace falta un codificador propio.

## Steps BDD nuevos (`features/steps/reserva.steps.ts`)

| Step | Cómo |
|---|---|
| `veo los campos …` | `getByLabel` de cada uno |
| `veo el error {string} junto al campo {string}` | El texto está en el elemento que referencia `aria-describedby` del campo |
| `el foco está en el campo {string}` | `toBeFocused()` |
| `escribo {string} en el campo {string}` / `completo el formulario con datos ficticios válidos` | `getByLabel(...).fill(...)` con "Huésped Ficticio", `huesped@ejemplo.test` y 2 huéspedes |
| `hago doble clic en el botón {string}` | `dblclick()` |
| `existe {int} solicitud {string} para … del … al …` | Lee `reservas` del emulador con `Bearer owner` y cuenta |
| `no se creó ninguna solicitud` | Lo mismo, esperando 0 |
| `el guardado de solicitudes no responde` | `page.route('**/documents:commit', abort)` |
| `las noches del … al … se ocupan en …` | Escribe `ocupacion` en el emulador |
| `el campo {string} conserva lo que escribí` | `toHaveValue(...)` |
| `veo un error que empieza con {string}` | Texto con una expresión regular `^…` |

El hook `Before @emulador` ya borra la base, así que cada escenario empieza sin solicitudes. `reserva.feature` se etiqueta `@emulador`.

## Accesibilidad y seguridad (resumen)

- Cada campo tiene su `<label>`, los errores están en texto y asociados al campo, el foco va al primer error y la confirmación y los errores generales se anuncian con `aria-live`.
- Todo texto del usuario se muestra como **texto** (Jaspr escapa `.text(...)`), nunca como HTML.
- No hay datos personales reales: el BDD usa nombres y correos `@ejemplo.test`.

## Decisiones y alternativas descartadas

- **Id generado en el navegador + precondición**, en lugar de solo desactivar el botón: protege también contra los reintentos de red y el doble envío desde otra pestaña.
- **`creadaEn` del servidor**: el navegador no puede falsear la fecha.
- **Reglas probadas con `rules-unit-testing`**, no solo a través del BDD: el BDD prueba la interfaz, pero no los intentos maliciosos que la interfaz nunca haría.
- **Sin CAPTCHA ni App Check** en el MVP (fuera de alcance en la spec): se documenta como riesgo de spam en `docs/seguridad.md`.

## Riesgos

- Sin App Check, cualquiera puede crear solicitudes válidas con un script (spam). Mitigación: las reglas limitan el formato y el tamaño, y la familia rechaza desde el panel. Se documenta.
- `firebase` 13 (que necesita `rules-unit-testing`) suma dependencias de desarrollo. Se revisan con `npm audit`.

## Ajustes durante la implementación

- **Envío duplicado comprobado en el emulador:** un segundo `commit` con la misma id responde `409 ALREADY_EXISTS` (no `FAILED_PRECONDITION`); el cliente trata los dos como "ya creada". En producción, Firestore podría evaluar primero las reglas y responder `403` (sería un `update`, que las reglas prohíben). Solo pasaría si la primera respuesta se pierde y el huésped reintenta: vería "No pudimos enviar…" aunque la solicitud sí llegó. Se documenta en `docs/seguridad.md` como límite conocido.
- **Estados del ViewModel:** "Enviando" es un indicador (`enviando`) dentro de `FormularioEditando`, porque mientras se envía el formulario sigue visible con lo escrito. Se agregó `FormularioCargando` para el pre-render en el servidor.
- **Envío del formulario:** el botón `type="submit"` envía con `onClick`; con Enter en un campo, el navegador hace clic en ese botón (envío implícito de HTML). El evento `submit` del `<form>` solo evita recargar la página. Motivo: `Event.preventDefault()` no existe fuera del navegador y no se podía probar en `dart test`.
- **`DatosInvalidos`** vive en `core/domain/fallos.dart` (porque `FalloApp` es `sealed`) y guarda los errores como `Map<Enum, String>` para no depender de `CampoReserva`.
- **Criterio 4 en el BDD:** con la capacidad real (Casa del Árbol: 4), el escenario comprueba el mensaje exacto junto al campo, así que el step "veo un error que empieza con" no hizo falta.
- **Vulnerabilidad de `@grpc/grpc-js` 1.9.x** (alta, la trae `firebase` 13): se fuerza la 1.14.7 con `overrides` en `package.json`. Las 22 pruebas de reglas pasan con esa versión.
- **Criterio 9 en el BDD:** el enlace "Cabañas" también está en la cabecera, así que el step `veo el enlace "Cabañas"` siempre lo encuentra. El test de componente comprueba que el formulario muestra su propio enlace a `/cabanas`.
