# Plan 005 – Panel de la familia

- **Estado:** Aprobado
- Parte de la spec 004: lee las `reservas` pendientes y, al aprobar, crea las noches de `ocupacion` que el calendario de la spec 003 ya sabe leer. Reutiliza `Fecha`, `RangoFechas`, `Result`, `SolicitudReserva`, `FirestoreRestClient` y `di_cliente.dart`.
- Es la primera feature con **inicio de sesión** y la que cierra el ciclo del MVP (solicitar → aprobar → ocupado).

## Cómo funciona (decisiones técnicas)

| Tema | Decisión | Por qué |
|---|---|---|
| Inicio de sesión | **Firebase Auth por REST**: `accounts:signInWithPassword` (correo y contraseña) con `package:http`, igual que Firestore. Devuelve `idToken` y `localId` (uid). | Mantiene la decisión 2 de la arquitectura (sin SDK de JS). Se simula con `MockClient` y funciona igual contra el **emulador de Auth**. |
| Sesión | El `idToken` vive **solo en memoria**, dentro del ViewModel. Nunca va a `localStorage` ni a cookies. | Lo pide la spec. Al recargar la página hay que volver a entrar. |
| Token vencido | El `idToken` dura 1 hora. Si Firestore responde `401`, el panel vuelve al inicio de sesión con "Tu sesión expiró. Vuelve a iniciar sesión". | Es más simple y seguro que renovar el token. Se documenta como límite conocido. |
| ¿Es de la familia? | Después de iniciar sesión se lee `admins/{uid}` con el token. Si no existe, aparece "No tienes acceso a este panel" y se descarta el token (criterio 3). | La protección real está en las reglas; esto solo decide qué se muestra. |
| Listar | `documents:runQuery` con `estado == <valor>`: una consulta por estado (pendiente, aprobada y rechazada). Se ordena por `llegada` **en Dart**. | Un filtro de igualdad no necesita un índice compuesto. Ordenar en el servidor por otro campo sí lo necesitaría. |
| Aprobar (criterios 6 y 7) | **Un solo `documents:commit`**: (1) `update` de `reservas/{id}` con `updateMask` `[estado, decididaEn]`, `estado = 'aprobada'` y `decididaEn = REQUEST_TIME`; (2) por cada noche, `update` de `ocupacion/{cabanaId}_{fecha}` con `currentDocument.exists = false`. | Es la decisión 3 de la arquitectura: si una noche ya está tomada, Firestore rechaza **todo** el commit, así que nunca queda una aprobación a medias. |
| Mensaje de conflicto | Si el commit falla por la precondición, se hace un `batchGet` de esas noches para saber cuáles están ocupadas: "No se puede aprobar: 12/01/2027, 13/01/2027 y 14/01/2027 ya están ocupadas en Casa del Árbol". | La base de datos da la garantía; la consulta posterior solo sirve para dar un mensaje útil. |
| Rechazar (criterio 8) | Un `commit` que cambia solo `estado = 'rechazada'` y `decididaEn`. | — |
| Confirmación (criterios 5 y 8) | Un **diálogo dentro de la página** (`role="alertdialog"`, con la pregunta como título accesible y los botones "Sí, aprobar" / "Sí, rechazar" y "Cancelar"). Al abrirse, el foco va a "Cancelar" (la opción segura); Escape cancela. | `window.confirm` no se puede probar en `dart test` y Playwright cierra solo los diálogos nativos. Este es el *checkpoint* de control humano del proyecto. |

## Reglas de Firestore (cambios)

```text
function esFamilia() { request.auth != null && exists(/databases/$(database)/documents/admins/$(request.auth.uid)) }
```

| Colección | Visitante | Cuenta sin acceso | Familia |
|---|---|---|---|
| `reservas` | crear (igual que en la 004) | crear | **leer y listar**; **actualizar** solo `estado` y `decididaEn`, solo si estaba `pendiente`, a `aprobada` o `rechazada`, con `decididaEn == request.time` |
| `ocupacion` | `get` | `get` | **crear** solo si: el id es `cabanaId_fecha`, los campos son exactamente `cabanaId`, `fecha` y `reservaId`, y **`getAfter(reservas/reservaId)`** está `aprobada`, es de esa cabaña y la fecha cae entre su llegada (incluida) y su salida (excluida). Las fechas `AAAA-MM-DD` se comparan como texto. |
| `admins` | — | — | `get` de **su propio** documento; nadie escribe desde el sitio |

- **`getAfter`** obliga a que cada noche se cree en el **mismo commit** que aprueba su reserva: ni siquiera la familia puede ocupar noches sueltas.
- **Sin borrar ni modificar `ocupacion`:** cancelar una reserva quedó fuera del MVP (spec 005, decisiones), así que se da el mínimo permiso. Esto corrige la tabla de `docs/arquitectura.md` §3, que decía "crear y borrar".
- **Pruebas nuevas** en `firestore-tests/reglas.test.mjs` (con `authenticatedContext`):
  - Ni un visitante ni una cuenta sin acceso pueden leer o listar `reservas`, cambiarles el estado, crear `ocupacion` ni leer `admins` ajenos.
  - La familia **puede** listar, aprobar (reserva y noches en un lote), rechazar y leer su propio `admins`.
  - La familia **no** puede:
    - cambiar otros campos (nombre, fechas);
    - decidir una solicitud que ya no está pendiente;
    - volver una aprobada a `pendiente`;
    - crear una noche fuera del rango, de otra cabaña o de una reserva no aprobada;
    - sobrescribir ni borrar una noche;
    - escribir en `admins`.

## Domain (`lib/features/panel/domain/`)

| Tipo | Nombre | Responsabilidad |
|---|---|---|
| Entidad | `SesionFamilia` | `uid` y `token` (credencial opaca para la capa de datos) |
| Enum | `EstadoReserva` | `pendiente`, `aprobada`, `rechazada` |
| Entidad | `ReservaGestionada` | Una `SolicitudReserva` (spec 004) + su `EstadoReserva` |
| Interfaz | `AutenticacionRepository` | `iniciarSesion(correo, contrasena) → Result<SesionFamilia>` |
| Interfaz | `PanelRepository` | `esFamilia(sesion)`, `listar(sesion, estado)`, `aprobar(sesion, reserva)`, `rechazar(sesion, reserva)`, `nochesOcupadas(cabanaId, noches)` |
| Fallos nuevos | `CredencialesInvalidas`, `SinAcceso`, `SesionExpirada`, `NochesOcupadas(Set<Fecha>)` | Se suman a `FalloApp` (`core/domain/fallos.dart`) |
| Caso de uso | `IniciarSesionFamilia` | Inicia sesión y comprueba `admins` → `SesionFamilia`, `CredencialesInvalidas` o `SinAcceso` |
| Caso de uso | `ListarSolicitudes` | Las tres listas; las pendientes ordenadas por llegada (y por nombre si empatan) |
| Caso de uso | `AprobarSolicitud` | Solo aprueba pendientes; si hay conflicto, devuelve `NochesOcupadas` con las noches tomadas |
| Caso de uso | `RechazarSolicitud` | Solo rechaza pendientes |

"Cerrar sesión" no es un caso de uso: el ViewModel descarta la sesión que tiene en memoria (criterio 9).

## Data

- **`FirebaseAuthRestClient`**: `POST {AUTH_URL}/accounts:signInWithPassword?key={API_KEY}`.
  - `EMAIL_NOT_FOUND`, `INVALID_PASSWORD`, `INVALID_LOGIN_CREDENTIALS`, `INVALID_EMAIL` y `USER_DISABLED` → `CredencialesInvalidas` (mismo mensaje para todos, criterio 2).
  - `TOO_MANY_ATTEMPTS_TRY_LATER` → un aviso propio ("Demasiados intentos. Espera unos minutos").
- **`FirestoreRestClient` (refactor):**
  - todas las operaciones aceptan un `token` opcional (`Authorization: Bearer`);
  - se agregan `consultar(coleccion, campo, valor)` (runQuery) y `commit(List<Escritura>)`;
  - `crearDocumento` (004) pasa a usar `commit`;
  - `401` → `SesionExpirada`, `403` → `SinAcceso`, precondición (`409` o `400` con `FAILED_PRECONDITION`) → `PrecondicionFallida` (interno de data).
- **`AutenticacionRepositoryFirebase`** y **`PanelRepositoryFirestore`** (este convierte documentos ↔ `ReservaGestionada`).
- Pruebas con `MockClient`: los cuerpos exactos (signIn, runQuery, commit de aprobar con N noches, rechazar), los errores de Auth, 401/403, precondición, red y *timeout*.

## Presentation (`lib/features/panel/presentation/`)

| Pieza | Tipo | Responsabilidad |
|---|---|---|
| `PanelPage` | Página `/panel` (servidor) | `h1` "Panel de la familia", `Document.head` con título "Panel – Tree Tops Lodge" y `robots: noindex, nofollow`. **No** aparece en la cabecera. |
| `PanelViewModel` | Dart puro | Estados `sealed`: `PanelSinSesion(error?, entrando)`, `PanelCargando`, `PanelListo(pendientes, aprobadas, rechazadas, confirmacion?, aviso?, procesando)`. Acciones: `iniciarSesion`, `pedirAprobar`/`pedirRechazar` (abren la confirmación), `confirmar`, `cancelar`, `cerrarSesion`. `SesionExpirada` en cualquier acción → `PanelSinSesion` con aviso. |
| `InicioSesionView` | Componente puro | `form` con `aria-label` "Iniciar sesión", campos "Correo electrónico" y "Contraseña" (`type=password`, `autocomplete=current-password`), botón "Iniciar sesión" / "Entrando…" y error con `role="alert"` |
| `PanelView` | Componente puro | Botón "Cerrar sesión"; secciones `h2` "Pendientes", "Aprobadas" y "Rechazadas" (con la cantidad); cada solicitud es un `article` con `h3` = nombre y una lista `dl` con Cabaña, Fechas, Noches, Huéspedes, Contacto y Mensaje ("Sin mensaje" si está vacío); botones "Aprobar" y "Rechazar" en las pendientes; el diálogo de confirmación; avisos con `aria-live`. Todo texto del huésped se muestra **como texto** (prueba con `<script>` en el mensaje). |
| `PanelFamilia` | **`@client`** | Crea el ViewModel con `di_cliente.dart`, mueve el foco (al diálogo al abrirlo, al primer campo al volver al inicio de sesión) y maneja Escape en el diálogo. Recibe un resumen del catálogo para mostrar el nombre de cada cabaña. |

## Configuración y entornos

- `firebase.json`: se agrega el **emulador de Auth** (`127.0.0.1:9099`). Los scripts `bdd:emulador`, `reglas` y `emulador` pasan a `--only firestore,auth`.
- `di_cliente.dart`: `AUTH_URL` (por defecto `http://127.0.0.1:9099/identitytoolkit.googleapis.com/v1`) y `FIREBASE_API_KEY` (por defecto `demo-api-key`, que el emulador acepta).
  - En producción, el job de despliegue pasa `--dart-define-client=AUTH_URL=https://identitytoolkit.googleapis.com/v1` y `FIREBASE_API_KEY=${{ vars.FIREBASE_API_KEY }}`.
  - La clave web **no es secreta** (arquitectura §5), por eso va en `vars` y no en `secrets`.
- Las cuentas de la familia se crean a mano en la consola de Firebase, junto con su documento `admins/{uid}`. Se documenta en `docs/despliegue.md`.

## BDD (`features/panel.feature`)

- Se quita `@pendiente` y se agregan `@emulador` y `@panel`.
- **Ajuste propuesto:** se agrega `Antecedentes: Dado que hoy es "2027-01-05"`, como en la 003 y la 004, para que el calendario de los criterios 6 y 7 no dependa de la fecha real. No cambia ningún criterio.
- **Datos de prueba** en `features/datos/panel.json`, todos ficticios:
  - las cuentas `familia@ejemplo.test` y `visitante@ejemplo.test`, con una contraseña ficticia que solo existe en el emulador;
  - las dos solicitudes pendientes del feature;
  - la reserva aprobada que corresponde a las noches que ya están en `ocupacion.json`.
- **Hook `Before @panel`:** borra las cuentas del emulador de Auth, crea las dos cuentas (`accounts:signUp`), guarda `admins/{uid}` de la familia y carga las solicitudes.

| Step nuevo | Cómo |
|---|---|
| `veo el formulario {string}` | `getByRole('form', { name })` |
| `no veo ninguna solicitud` | 0 `article` en la página |
| `inicio sesión con {string} y una contraseña incorrecta` / `inicio sesión como {string}` | Llena "Correo electrónico" y "Contraseña" y pulsa "Iniciar sesión" |
| `que inicié sesión como familia` | Lo anterior + esperar la sección "Pendientes" |
| `veo {int} solicitudes pendientes` / `la primera solicitud es de {string}` | Los `article` de la sección "Pendientes" y el `h3` del primero |
| `cada solicitud muestra cabaña, fechas, …` | Cada `article` tiene los `dt` esperados |
| `pulso {string} en la solicitud de {string}` | El botón dentro del `article` con ese `h3` |
| `se me pide confirmar {string}` / `acepto la confirmación` / `cancelo la confirmación` | `getByRole('alertdialog', { name })` y sus botones |
| `la solicitud de {string} aparece en {string}` / `… sigue en las pendientes` | El `article` dentro de la sección con ese `h2` |
| `veo un texto que empieza con {string}` | `getByText(/^…/)` |
| `en {string} el día {string} (no) aparece como {string}` | Abre la página, va al mes y reutiliza los helpers de `disponibilidad.steps.ts` (se mueven a `features/soporte/`) |

## Accesibilidad y seguridad (resumen)

- El inicio de sesión tiene etiquetas, el error se anuncia con `role="alert"` y nunca dice si falló el correo o la contraseña.
- El diálogo usa `role="alertdialog"` con `aria-modal`, el foco va a "Cancelar" y Escape cierra; al cerrarlo, el foco vuelve al botón que lo abrió.
- El token solo vive en memoria; `/panel` es `noindex, nofollow` y no está en el menú.
- **La autorización real está en las reglas**, probadas contra visitantes y cuentas sin acceso. Firebase Auth limita por su cuenta los intentos repetidos de inicio de sesión.

## Decisiones y alternativas descartadas

- **Auth por REST** en lugar del SDK de JS: es coherente con Firestore por REST, se puede probar y no agrega peso al sitio público.
- **Ordenar en Dart** en lugar de `orderBy`: evita un índice compuesto, y con decenas de solicitudes no cambia el rendimiento. Si algún día hubiera miles, se agregaría paginación con índice.
- **`getAfter` en las reglas de `ocupacion`**: con esto, ni una cuenta de la familia comprometida o un error de la interfaz pueden bloquear noches sin una reserva aprobada.
- **Diálogo propio** en lugar de `window.confirm`: se puede probar, es accesible y respeta el estilo del sitio.

## Riesgos

- **Expiración del token:** si la familia deja el panel abierto más de una hora, tiene que volver a entrar. Se acepta en el MVP y se documenta.
- **Contraseña débil:** si la familia elige una contraseña débil, el panel queda expuesto. Se recomienda una contraseña larga en `docs/seguridad.md`; la autenticación en dos pasos queda fuera del MVP.
- **La lista de aprobadas crece sin límite:** se acepta en el MVP. Si molesta, se mostrarán solo las de los próximos meses (spec futura).

## Ajustes durante la implementación

- **`AprobarSolicitud` revisa las noches también ante un error inesperado.** En producción, Firestore puede evaluar las reglas antes que la precondición `exists=false`. Crear una noche que ya existe sería un `update` que las reglas prohíben, así que la respuesta podría ser `403` y no `ALREADY_EXISTS`. Si después de un error hay noches ocupadas, el panel muestra el conflicto (criterio 7) en lugar de un error genérico.
- **`403` sigue siendo `ErrorInesperado`**, no `SinAcceso`: el acceso se decide al iniciar sesión con `admins/{uid}`, y un `403` después indica un rechazo de las reglas. Solo `401` se convierte en `SesionExpirada`.
- **`PrecondicionFallida`** se sumó a `FalloApp`. La produce `FirestoreRestClient.commit` y cada repositorio la traduce: doble envío = éxito en la 004, `NochesOcupadas` en la 005.
- **Sin `FirebaseAuthRestClient` aparte:** `AutenticacionRepositoryFirebase` habla directamente con la API REST de Auth, porque una capa más no aportaba nada.
- **Una sola vista, `PanelFamiliaView`**, con las acciones agrupadas en `AccionesPanel`, en lugar de dos componentes (`InicioSesionView` y `PanelView`). El inicio de sesión es una parte de la misma vista.
- **Estado `PanelError`** (no estaba en el plan) para cuando no se pueden cargar las solicitudes, con los botones "Reintentar" y "Cerrar sesión".
- **Lista de solicitudes:** el ViewModel recarga las tres listas después de cada decisión, así también aparecen las decisiones que tomó otra cuenta de la familia.
- **Steps BDD:** `irAlMes` (en `features/soporte/calendario.ts`) ahora espera a que cada mes esté dibujado antes de pulsar "Mes siguiente". Antes, si se pulsaba mientras cargaba, los clics se acumulaban y el calendario se pasaba de largo. Esto también hace más estables los escenarios de la 003.
- **Despliegue:** el CI pasa `AUTH_URL` y `FIREBASE_API_KEY` (variable `vars.FIREBASE_API_KEY`). `docs/despliegue.md` explica cómo crear las cuentas de la familia y su documento `admins/{uid}`.
