# API y modelo de datos – Tree Tops

El sitio no tiene un backend propio: las islas `@client` usan directamente las **API REST de Firebase** desde el navegador. Este documento describe las llamadas, los datos y la configuración. Los permisos están en [seguridad.md](seguridad.md).

## 1. Configuración por entorno

Los valores se pasan al build del navegador con `jaspr build --dart-define-client=NOMBRE=valor`. Se leen en `lib/app/di_cliente.dart`. Los nombres están en [`.env.example`](../.env.example).

| Variable | Por defecto (Firebase Emulator) | Producción |
|---|---|---|
| `FIRESTORE_URL` | `http://127.0.0.1:8085/v1` | `https://firestore.googleapis.com/v1` |
| `FIREBASE_PROJECT_ID` | `demo-treetops` | `vars.FIREBASE_PROJECT_ID` |
| `AUTH_URL` | `http://127.0.0.1:9099/identitytoolkit.googleapis.com/v1` | `https://identitytoolkit.googleapis.com/v1` |
| `FIREBASE_API_KEY` | `demo-api-key` | `vars.FIREBASE_API_KEY` (no es secreta) |

## 2. Llamadas

`{doc}` = `{FIRESTORE_URL}/projects/{FIREBASE_PROJECT_ID}/databases/(default)/documents`

| Operación | Método y URL | Quién | Dónde en el código |
|---|---|---|---|
| Iniciar sesión | `POST {AUTH_URL}/accounts:signInWithPassword?key={FIREBASE_API_KEY}` con `{email, password, returnSecureToken: true}` → `{localId, idToken}` | Familia | `AutenticacionRepositoryFirebase` |
| Leer documentos por id | `POST {doc}:batchGet` con `{documents: [...]}` | Visitante (`ocupacion`), familia (`admins/{uid}`) | `FirestoreRestClient.batchGet` |
| Consultar por igualdad | `POST {doc}:runQuery` con `structuredQuery` (`from` + `fieldFilter EQUAL`) | Familia (`reservas` por `estado`) | `FirestoreRestClient.consultar` |
| Escribir de forma atómica | `POST {doc}:commit` con `writes` (`update`, `updateMask`, `updateTransforms`, `currentDocument`) | Visitante (crear solicitud), familia (aprobar o rechazar) | `FirestoreRestClient.commit` |

Las llamadas de la familia van con `Authorization: Bearer {idToken}`. El token vive solo en memoria.

### Sincronización con Airbnb (spec 007, fuera del navegador)

`bin/sincronizar_airbnb.dart` corre en GitHub Actions cada hora (`.github/workflows/sincronizar-airbnb.yml`). No es parte del sitio: usa una **cuenta de servicio** (`googleapis_auth`), no la sesión de la familia.

| Operación | Método y URL | Notas |
|---|---|---|
| Leer el calendario de una cabaña | `GET {AIRBNB_ICAL_<CABANA>}` (formato iCalendar, `.ics`) | URL **secreta** en GitHub Secrets; nunca aparece en logs ni en errores |
| Leer las noches de la cabaña | `POST {doc}:runQuery` (`ocupacion` por `cabanaId`) | Para saber cuáles vienen de Airbnb y cuáles de la web |
| Agregar y quitar noches de Airbnb | `POST {doc}:commit` con `update` y `delete` | De a 400 escrituras por commit. Solo toca noches con `origen: 'airbnb'`, desde hoy y 548 días hacia adelante; nunca las noches de reservas web ni las pasadas |

### Enlaces a otros sitios

| Enlace | Formato | Spec |
|---|---|---|
| Reservar en Airbnb | `https://www.airbnb.com.ec/rooms/{id}?check_in=AAAA-MM-DD&check_out=AAAA-MM-DD` (pestaña nueva) | 008 |
| Ver en el mapa | `https://www.google.com/maps/search/?api=1&query={ubicación codificada}` (pestaña nueva) | 010 |

### Respuestas y fallos

| Respuesta | Fallo en Dart (`FalloApp`) | Qué ve el usuario |
|---|---|---|
| Sin red o sin respuesta en 10 s | `SinConexion` | Mensaje para reintentar |
| `401` | `SesionExpirada` | Panel: "Tu sesión expiró. Vuelve a iniciar sesión" |
| `409 ALREADY_EXISTS` / `400 FAILED_PRECONDITION` en un commit | `PrecondicionFallida` → doble envío = éxito (004), `NochesOcupadas` (005) | Confirmación normal, o "No se puede aprobar: … ya están ocupadas en …" |
| Auth: `INVALID_LOGIN_CREDENTIALS`, `EMAIL_NOT_FOUND`, `INVALID_PASSWORD`, `INVALID_EMAIL`, `USER_DISABLED` | `CredencialesInvalidas` | "Correo o contraseña incorrectos" |
| Auth: `TOO_MANY_ATTEMPTS_TRY_LATER` | `DemasiadosIntentos` | "Demasiados intentos. Espera unos minutos…" |
| Otro código o formato | `ErrorInesperado` | Mensaje genérico para reintentar |

## 3. Colecciones

Las fechas son **texto `AAAA-MM-DD`**, sin hora (evita errores de zona horaria).

### `reservas/{id}`

El `id` tiene 20 caracteres aleatorios y lo genera el navegador.

| Campo | Tipo | Notas |
|---|---|---|
| `cabanaId` | texto | slug de `content/cabanas.json` |
| `llegada`, `salida` | texto | `AAAA-MM-DD`; la salida no es una noche ocupada; mínimo 5 noches |
| `huespedes` | entero | de 1 a 20 en las reglas; hasta la capacidad de la cabaña en el dominio |
| `nombre` | texto | 1 a 80 caracteres |
| `correo`, `telefono` | texto | al menos uno no vacío; ≤ 120 y ≤ 20 |
| `mensaje` | texto | ≤ 500 (puede ser `""`) |
| `estado` | texto | `pendiente` → `aprobada` o `rechazada` |
| `creadaEn` | marca de tiempo | la pone el servidor al crear |
| `decididaEn` | marca de tiempo | la pone el servidor al aprobar o rechazar |

### `ocupacion/{cabanaId}_{AAAA-MM-DD}`

Un documento por noche ocupada. Dos orígenes:

| Origen | Campos | Quién lo crea |
|---|---|---|
| Reserva web aprobada (spec 005) | `cabanaId`, `fecha`, `reservaId` | La familia, en el mismo commit que aprueba la reserva |
| Airbnb (spec 007) | `cabanaId`, `fecha`, `origen: 'airbnb'` | La sincronización horaria (cuenta de servicio) |

El calendario del sitio no distingue el origen: ambas se ven como "Ocupada". Como el id es `{cabanaId}_{fecha}`, una noche nunca puede estar ocupada dos veces.

### `admins/{uid}`

Un documento vacío por cuenta de la familia. Se crea a mano en la consola ([despliegue.md](despliegue.md)).

## 4. Contenido estático (no es API)

`content/home.json` y `content/cabanas.json` (incluye el enlace público de Airbnb y la `ubicacion` de cada cabaña) se leen **durante el build** (`lib/app/di.dart`, con `dart:io`) y quedan dentro del HTML. Para cambiar un texto o un precio se edita el JSON y se vuelve a desplegar. El formulario de reserva y el panel reciben un resumen del catálogo (id, nombre, capacidad, precio y estadía mínima) como parámetro JSON del componente `@client`.

## 5. Rutas del sitio

| Ruta | Tipo | Spec |
|---|---|---|
| `/` | estática | 001 |
| `/cabanas` | estática | 002 |
| `/cabanas/{id}` (una por cabaña) | estática + calendario `@client` | 002, 003, 008, 010 |
| `/reservar?cabana=&llegada=&salida=` | estática + formulario `@client` (`noindex`) | 004 |
| `/panel` | estática + panel `@client` (`noindex, nofollow`) | 005 |
| `/404.html` | estática | 002 |
