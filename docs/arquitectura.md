# Arquitectura – Tree Tops

> Alcance y usuarios: ver [propuesta.md](propuesta.md). Este documento explica **cómo** está construido el sistema y **por qué**.

## 1. Vista general

Tree Tops es un **sitio estático con islas interactivas**:

- Las páginas de contenido (inicio y cabañas) se **pre-renderizan a HTML** cuando se construye el sitio (`jaspr build`). Así cargan rápido y Google las puede indexar.
- Lo que cambia con el uso (la disponibilidad, la solicitud de reserva y el panel de la familia) son **componentes `@client`**: se compilan a JavaScript y se montan solo en su parte de la página.
- Los datos que cambian se guardan en **Cloud Firestore**, al que se accede por su **API REST** desde el navegador. La autenticación de la familia usa **Firebase Authentication**. No hay un servidor propio.

```mermaid
flowchart LR
  subgraph Navegador
    HTML[HTML pre-renderizado<br/>inicio, cabañas]
    ISL["Componentes @client<br/>disponibilidad · reserva · panel"]
  end
  subgraph Firebase["Firebase (plan Spark, gratuito)"]
    HOST[Hosting<br/>build/jaspr]
    FS[(Cloud Firestore)]
    AUTH[Authentication]
  end
  subgraph Build["Build (CI / local)"]
    CONTENT[content/*.json] --> JB[jaspr build]
  end
  JB --> HOST
  HOST --> HTML
  HTML --- ISL
  ISL -- REST + reglas de seguridad --> FS
  ISL -- REST: inicio de sesión --> AUTH
```

| Tipo de dato | Dónde vive | Quién lo cambia |
|---|---|---|
| Contenido (nombres de las cabañas, descripciones, capacidad, fotos, textos) | `content/*.json` y `web/images/` (versionado en Git) | La familia, mediante un PR |
| Reservas y ocupación | Cloud Firestore | Los huéspedes (crean solicitudes) y la familia (aprueba o rechaza) |

## 2. Capas (Clean Architecture)

```mermaid
flowchart TB
  P["presentation<br/>páginas Jaspr, componentes @client, ViewModels"] --> D
  DA["data<br/>repositorios, fuentes REST/JSON, DTOs"] --> D
  D["domain (Dart puro)<br/>entidades, interfaces de repositorio, casos de uso"]
  DI["lib/app/di.dart<br/>(composition root, get_it)"] -.conecta.-> P
  DI -.conecta.-> DA
```

**Regla de dependencias:** las flechas apuntan hacia `domain`. `domain` no importa `package:jaspr`, `package:http` ni nada de `data`. `presentation` solo conoce **casos de uso**, nunca repositorios concretos.

```
lib/
  app/            app.dart (rutas), di.dart (composition root)
  core/           Result<T>, errores, RangoFechas, tema/estilos compartidos
  features/
    cabanas/        domain · data (JSON de content/) · presentation (catálogo y detalle)
    disponibilidad/ domain · data (Firestore REST) · presentation (calendario @client)
    reservas/       domain · data (Firestore REST) · presentation (formulario @client)
    panel/          domain · data (Auth + Firestore REST) · presentation (panel @client)
```

### 2.1 Domain

| Entidades / value objects | Interfaces de repositorio | Casos de uso (una clase, un `call()`) |
|---|---|---|
| `Cabana` (id, nombre, capacidad, descripción, fotos) | `CabanaRepository` | `ObtenerCabanas`, `ObtenerCabana` |
| `RangoFechas` (llegada, salida; valida salida > llegada) | `DisponibilidadRepository` | `ConsultarDisponibilidad` |
| `SolicitudReserva` (cabaña, rango, huésped, contacto, nº de huéspedes) | `ReservaRepository` | `SolicitarReserva` |
| `Reserva` + `EstadoReserva { pendiente, aprobada, rechazada }` | `AuthRepository` | `IniciarSesionAdmin`, `ListarSolicitudes`, `AprobarReserva`, `RechazarReserva` |

Los errores no se propagan como excepciones entre capas. Cada caso de uso devuelve un `Result<T>` (una clase `sealed` con `Exito` y `Fallo`), y los fallos son tipos concretos: `FechasNoDisponibles`, `DatosInvalidos`, `SinConexion` y `NoAutorizado`. Esto obliga a la UI a manejar cada caso y hace que las pruebas sean explícitas.

### 2.2 Data

- `CabanaJsonDataSource`: lee `content/cabanas.json` **solo durante el build** (en el servidor). Así la información de las cabañas queda dentro del HTML.
- `FirestoreRestClient`: un cliente pequeño sobre [`package:http`](https://pub.dev/packages/http) que convierte los documentos de Firestore a DTOs y los DTOs a entidades. Recibe el `http.Client` **inyectado**, así que en las pruebas se usa `MockClient` de `package:http/testing`, sin red.
- `FirebaseAuthRestDataSource`: inicia sesión con `accounts:signInWithPassword` y guarda el ID token en memoria (no en `localStorage`).

### 2.3 Presentation: patrón MVVM

Cada componente interactivo tiene un **ViewModel** en Dart puro que llama a los casos de uso y expone un estado inmutable:

```
DisponibilidadView (@client, StatefulComponent)  ──escucha──▶  DisponibilidadViewModel
                                                                    │ llama
                                                                    ▼
                                                        ConsultarDisponibilidad()
```

- El estado se modela como `sealed class` (`Inicial`, `Cargando`, `Listo(datos)`, `Error(mensaje)`). El componente **solo dibuja** el estado que recibe y le avisa al ViewModel de las acciones del usuario.
- Los ViewModels se prueban con `dart test` y casos de uso simulados con `mocktail`. Los componentes se prueban con `jaspr_test`.
- **Asincronía:** cada llamada de red tiene un *timeout*; mientras dura se muestra `Cargando` y el botón se desactiva (para evitar envíos dobles). Los errores se muestran con un mensaje claro y la opción de reintentar.

## 3. Modelo de datos (Firestore)

```mermaid
erDiagram
  RESERVAS {
    string id PK
    string cabanaId
    date llegada
    date salida
    int huespedes
    string nombre
    string contacto
    string estado "pendiente | aprobada | rechazada"
    timestamp creadaEn
  }
  OCUPACION {
    string id PK "cabanaId_AAAA-MM-DD"
    string cabanaId
    string fecha "AAAA-MM-DD (texto, sin hora)"
    string reservaId FK
  }
  ADMINS {
    string uid PK
  }
  RESERVAS ||--o{ OCUPACION : "al aprobarse genera una por noche"
```

**Cómo se evita el *overbooking*:** cada noche ocupada es un documento cuyo id es `cabanaId_fecha`. Al aprobar una reserva, el sistema hace **un solo `commit` atómico** con dos cosas: cambia la reserva a `aprobada` y crea todos los documentos de `ocupacion` con la precondición `currentDocument.exists = false`. Si una noche ya estaba tomada, Firestore rechaza el commit completo y el panel muestra el conflicto. Esta garantía la da la base de datos y no depende de que la interfaz valide bien.

**Fechas como texto `AAAA-MM-DD`:** una noche es una fecha de calendario, no un instante. Guardarla como timestamp produce errores de zona horaria (Ecuador es UTC−5: la medianoche local es otro día en UTC). Las fechas de `reservas` (`llegada`, `salida`) siguen la misma regla.

**Lectura de la disponibilidad (spec 003):** para cada mes se calculan los ids de sus noches (`ocupacion/{cabanaId}_{fecha}`) y se piden con `documents:batchGet`. No hace falta un índice compuesto, y las reglas solo permiten `get`, no `list`, así que nadie puede listar la colección.

La colección `ocupacion` no tiene datos personales, así que se puede leer públicamente para mostrar la disponibilidad. Las `reservas` sí tienen datos de contacto y solo las lee la familia.

**Reglas de seguridad (resumen; el detalle irá en `firestore.rules` y [seguridad.md](seguridad.md)):**

| Colección | Visitante | Familia (`admins/{uid}` existe) |
|---|---|---|
| `reservas` | solo **crear**, con `estado == 'pendiente'`, campos y tipos válidos, tamaños limitados | leer y listar; cambiar **solo** `estado` (de `pendiente` a `aprobada` o `rechazada`) y `decididaEn` |
| `ocupacion` | leer de a un documento (`get`; sin `list`) | crear, solo en el mismo commit que aprueba la reserva (`getAfter`), dentro de su rango y de su cabaña. Nadie cambia ni borra noches (cancelar está fuera del MVP). |
| `admins` | — | leer su propio documento (nadie escribe desde el sitio) |

## 4. Flujo principal

```mermaid
sequenceDiagram
  actor H as Huésped
  participant UI as Reserva (@client)
  participant UC as SolicitarReserva
  participant FS as Firestore
  actor F as Familia
  H->>UI: elige fechas y completa el formulario
  UI->>UC: call(solicitud)
  UC->>UC: valida (rango, capacidad, datos)
  UC->>FS: ¿noches libres? (ocupacion)
  UC->>FS: crea reservas/{id} estado=pendiente
  FS-->>UI: OK → "Solicitud enviada"
  F->>FS: inicia sesión y lista las pendientes (panel)
  F->>FS: Aprobar → commit atómico (reserva + ocupacion)
  FS-->>F: OK, o conflicto si una noche ya estaba ocupada
```

## 5. Entornos

| Entorno | Firestore / Auth | Uso |
|---|---|---|
| Pruebas unitarias | `MockClient` (sin red) | `dart test` |
| Local y BDD en el CI | **Firebase Emulator** (gratis, proyecto `demo-treetops`, puerto 8085, requiere Java) | `npm run emulador`, `npm run bdd:emulador` |
| Producción | Proyecto de Firebase (plan Spark) | Sitio desplegado |

La URL base de Firestore y la clave web de Firebase se configuran por entorno (`.env.example` documenta sus nombres). La clave web de Firebase **no es secreta**, porque viaja al navegador; la protección real son las reglas de seguridad. Aun así, se restringe a los dominios del sitio. El emulador de Firestore usa el puerto 8085, porque el 8080 lo ocupa `jaspr serve`. La URL de Firestore y el proyecto se pasan con `jaspr build --dart-define-client=FIRESTORE_URL=… --dart-define-client=FIREBASE_PROJECT_ID=…`; sin ellos, el build apunta al emulador.

## 6. Decisiones (ADR resumidas)

| # | Decisión | Alternativas | Por qué |
|---|---|---|---|
| 1 | **Jaspr** (Dart) en modo static | Flutter Web, Next.js | Genera HTML real (bueno para el SEO y la velocidad) y mantiene Dart como en el curso. Flutter Web dibuja en un canvas difícil de indexar. |
| 2 | **Firestore por REST** con `package:http` | SDK de Firebase JS por interop; Supabase | Es Dart puro y fácil de simular en las pruebas, sin depender de un SDK de JS. Además ya usamos Firebase Hosting. |
| 3 | **Ocupación por noche** con precondición `exists=false` | Validar solo en la UI; Cloud Functions | Da una garantía atómica sin backend, y Cloud Functions requiere un plan de pago. |
| 4 | Contenido en `content/` y no en la base de datos | Un CMS; Firestore | El contenido cambia poco, queda versionado y revisado por PR, y se pre-renderiza. |
| 5 | **MVVM** con estados `sealed` | Riverpod, BLoC | No agrega dependencias, se prueba con `dart test` y basta para 3 islas interactivas. |
| 6 | `Result<T>` en lugar de excepciones | Excepciones | Los errores quedan explícitos en los tipos y la UI está obligada a manejarlos. |
| 7 | DI con `get_it` en **dos composition roots**: `lib/app/di.dart` (servidor, durante el build) y `lib/app/di_cliente.dart` (navegador) | Uno solo para todo | Los datasources del build leen `content/` con `dart:io`, que no compila para el navegador. Cada entorno registra solo lo suyo; `di_cliente.dart` se llama desde `main.client.dart`. |
| 8 | Fechas como texto `AAAA-MM-DD` y `batchGet` por mes | Timestamps; `runQuery` con índice compuesto | Sin errores de zona horaria, sin índices extra y sin permitir listar la colección (spec 003). |

## 7. Límites conocidos

- Sin pagos ni confirmación automática: la familia aprueba cada reserva a mano.
- La comprobación de disponibilidad que hace el visitante es informativa. Entre que consulta y que la familia aprueba, otra solicitud puede tomar esas fechas. Por eso la garantía final está en la aprobación (decisión 3).
- Las rutas de las cabañas (`/cabanas/<id>`) se generan durante el build a partir de `content/cabanas.json`, así que agregar una cabaña requiere volver a desplegar el sitio.
