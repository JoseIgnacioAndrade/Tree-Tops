# Plan 003 – Consulta de disponibilidad

- **Estado:** Aprobado
- Parte de la spec 002: el calendario va dentro de `SeccionDisponibilidad` (`section#disponibilidad`) de cada página de cabaña.
- Es la **primera feature con `@client`, con Firestore y con Firebase Emulator**.

## Decisiones técnicas verificadas antes de planificar

| Tema | Verificación | Decisión |
|---|---|---|
| Dependencias en el navegador | `di.dart` importa datasources con `dart:io`, que no compila para web | **Dos composition roots:** `lib/app/di.dart` (servidor, build) y `lib/app/di_cliente.dart` (navegador). Se actualiza `AGENTS.md`. |
| Configuración por entorno | `jaspr build` acepta `--dart-define-client` (jaspr_cli 0.23.5) | La URL de Firestore y el proyecto se pasan en el build: `FIRESTORE_URL`, `FIREBASE_PROJECT_ID`. Por defecto apuntan al emulador. |
| Emulador | Java 25 instalado; `firebase-tools` 15.38.1 requiere Node ≥ 20 (hay 24) | `firebase-tools` como **devDependency** (versión fija). Proyecto `demo-treetops`: el prefijo `demo-` hace que el emulador no necesite un proyecto real ni credenciales. Firestore en el puerto **8085** (el 8080 lo usa `jaspr serve`). |
| Fecha fija en BDD | Playwright 1.65 tiene `page.clock.setFixedTime` | "Dado que hoy es …" fija el reloj del navegador; el código lee la fecha a través de un `Reloj` inyectable. |
| HTTP en el navegador | `package:http` 1.6.0 (ya es dependencia transitiva; mantenido por el equipo de Dart) | Se agrega como dependencia directa; en las pruebas se usa `MockClient` de `package:http/testing`. |

## Cómo se leen las noches ocupadas (cambio respecto a `docs/arquitectura.md`)

- El documento `ocupacion/{cabanaId}_{AAAA-MM-DD}` guarda `fecha` como **texto `AAAA-MM-DD`**, no como timestamp. Una noche es una fecha de calendario, no un instante: así se evitan los errores de zona horaria (Ecuador es UTC−5 y un timestamp a medianoche cae en otro día en UTC).
- Para un mes se calculan los ids de sus 28–31 noches y se piden con **`documents:batchGet`**. No hace falta una consulta ni un índice compuesto, y las reglas solo necesitan `allow get` (no `list`), así que nadie puede listar la colección completa.
- Se actualizan `docs/arquitectura.md` §3 y el diagrama ER.

## Domain

**`lib/core/domain/`** (lo usarán también las specs 004 y 005)

| Tipo | Nombre | Responsabilidad |
|---|---|---|
| Value object | `Fecha` | Año, mes y día sin hora. `parse('2027-01-20')`, `toString()` → `AAAA-MM-DD`, `siguiente()`, `compareTo`, `diasHasta(otra)`. |
| Value object | `RangoFechas` | `llegada` y `salida` (exclusiva); exige `salida > llegada`; `noches` (cantidad) y `cadaNoche` (lista de `Fecha`). |
| Value object | `Mes` | Año y mes: `dias`, `siguiente()`, `anterior()`, `contiene(Fecha)`. |
| Interfaz | `Reloj` | `Fecha hoy()`. Implementación `RelojDelSistema` en `lib/core/data/`. |
| Resultado | `Result<T>` | `sealed`: `Exito(valor)` / `Fallo(error)`. |
| Errores | `FalloDisponibilidad` | `sealed`: `SinConexion`, `ErrorInesperado`. |

**`lib/features/disponibilidad/domain/`**

| Tipo | Nombre | Responsabilidad |
|---|---|---|
| Interfaz | `DisponibilidadRepository` | `Future<Result<Set<Fecha>>> nochesOcupadas(String cabanaId, Mes mes)` |
| Caso de uso | `ConsultarDisponibilidad` | `call(cabanaId, mes)` → `Result<Set<Fecha>>` |
| Caso de uso | `EvaluarSeleccion` (lógica pura, sin repositorio) | `call(llegada, salida, ocupadas, estadiaMinima, hoy)` → `EstadoSeleccion` **sealed**: `SinSeleccion`, `SoloLlegada`, `Valida(rango)`, `MenorQueMinimo(rango, minimo)`, `ConNochesOcupadas(rango)`. Si la salida es anterior o igual a la llegada, la fecha se toma como una nueva llegada. |
| Regla | Fechas pasadas y horizonte | No se puede seleccionar una noche anterior a `hoy`. Se navega desde el mes actual hasta 12 meses después (`mesesHaciaAdelante`, de `content/`). |

Las noches ocupadas se consultan **por mes**. Si un rango cruza dos meses, el ViewModel pide los dos antes de evaluar.

## Data (`lib/features/disponibilidad/data/`)

| Tipo | Nombre | Responsabilidad |
|---|---|---|
| Cliente | `FirestoreRestClient` (en `lib/core/data/`, lo reutilizan 004 y 005) | `batchGet(List<String> rutas)` → mapa ruta → documento o ausente. Recibe `http.Client`, la URL base y un *timeout* (10 s). Convierte un error de red o un *timeout* en `SinConexion`. |
| Repositorio (impl) | `DisponibilidadRepositoryFirestore` | Arma los ids `ocupacion/{cabanaId}_{fecha}` del mes, llama a `batchGet` y devuelve las fechas encontradas. |

Pruebas con `MockClient`: el JSON real de `batchGet` (`found` / `missing`), un 500, un error de red y un *timeout*.

## Presentation (`lib/features/disponibilidad/presentation/`)

| Pieza | Tipo | Responsabilidad |
|---|---|---|
| `DisponibilidadViewModel` | Dart puro (sin Jaspr) | Estado `sealed`: `Cargando`, `Listo(mes, ocupadas, seleccion)`, `Error(mensaje)`. Acciones: `iniciar()`, `mesSiguiente()`, `mesAnterior()`, `elegirDia(fecha)`, `reintentar()`. Notifica cambios con un `Stream`/callback. Calcula `puedeIrAnterior`, `puedeIrSiguiente` y la URL de "Continuar con la reserva". |
| `CalendarioView` | `StatelessComponent` puro | Dibuja el estado: título del mes ("enero 2027"), botones "Mes anterior" y "Mes siguiente", una cuadrícula de días donde cada día es un `<button>`. Los días ocupados dicen "Ocupada" en texto; los pasados están `disabled`; cada botón tiene `aria-label` (por ejemplo "20 de enero de 2027, libre") y `aria-pressed` si está seleccionado. Muestra el resumen, los mensajes y el botón "Continuar con la reserva" (`disabled` si no es válido). `aria-live="polite"` para "Cargando…" y los mensajes. |
| `DisponibilidadCalendario` | **`@client`** `StatefulComponent` | Parámetros serializables: `cabanaId`, `nombreCabana`, `estadiaMinimaNoches`, `mesesHaciaAdelante`. Crea el ViewModel con `ConsultarDisponibilidad` y `Reloj` de `di_cliente.dart` y redibuja `CalendarioView` en cada cambio. Es el único componente que se hidrata. |

"Continuar con la reserva" lleva a `/reservar?cabana=<id>&llegada=AAAA-MM-DD&salida=AAAA-MM-DD`. Esa página la crea la spec 004; mientras tanto, el criterio 7 se verifica con la ruta y los parámetros de la URL.

**Teclado (criterio 9):** como cada día y cada control es un `<button>` nativo, se recorren con Tab y se activan con Enter o Espacio sin código extra. El patrón ARIA *grid* (moverse con las flechas) queda fuera de esta spec; se anota como mejora.

**Fechas en español** ("enero 2027", "20/01/2027"): funciones propias en `presentation/formatos_fecha.dart`, sin `package:intl`, porque solo se necesitan los nombres de los 12 meses.

## Firestore y emulador

- `firebase.json` agrega `"emulators": {"firestore": {"port": 8085}, "ui": {"enabled": false}}` y `"firestore": {"rules": "firestore.rules"}`.
- `firestore.rules` (primera versión): `ocupacion/{id}` → `allow get: if true;`. Todo lo demás se niega por defecto. Las reglas de `reservas` y `admins` las agregan las specs 004 y 005.
- `package.json`: `firebase-tools` en devDependencies y el script `bdd:emulador` = `firebase emulators:exec --only firestore --project demo-treetops "npm run bdd"`.
- **Datos de prueba:** un hook `Before` de playwright-bdd borra la base del emulador (`DELETE /emulator/v1/projects/demo-treetops/databases/(default)/documents`) y carga las noches de `features/datos/ocupacion.json` (Casa del Árbol, del 2027-01-10 al 2027-01-14) con la cabecera `Authorization: Bearer owner`, que el emulador acepta para saltarse las reglas solo al cargar datos.
- Como todos los escenarios comparten el emulador, Playwright corre con **`workers: 1`**: es más lento, pero evita que un escenario borre los datos de otro.

## CI y scripts

- `.github/workflows/ci.yml`: agrega `actions/setup-java` (Temurin 21), `jaspr build --dart-define-client=FIRESTORE_URL=http://127.0.0.1:8085/v1 …` y ejecuta el BDD con `npm run bdd:emulador`.
- `scripts/verificar.ps1`: lo mismo en local.
- Producción: el job `deploy` construye con la URL real (`https://firestore.googleapis.com/v1`) y el `FIREBASE_PROJECT_ID` de las variables de GitHub. Hasta que se configure Firebase, el sitio desplegado mostraría "No pudimos cargar la disponibilidad", lo que es correcto: el error se maneja.

## Steps BDD nuevos (`features/steps/disponibilidad.steps.ts`)

| Step | Cómo |
|---|---|
| `que hoy es {string}` | `page.clock.setFixedTime(new Date('<fecha>T12:00:00'))`, antes de abrir la página |
| `veo el calendario de {string}` | Encabezado del calendario con ese texto |
| `el día {string} aparece como "Ocupada"` / `no aparece` | Botón del día (por su `aria-label`) que contiene o no el texto "Ocupada" |
| `el día {string} no se puede seleccionar` | El botón del día está `disabled` |
| `selecciono del {string} al {string}` | Clic en los dos días; si están en meses distintos, usa "Mes siguiente" |
| `el botón {string} está activado` / `desactivado` | `toBeEnabled` / `toBeDisabled` |
| `la disponibilidad no responde` / `vuelve a responder` | `page.route('**/documents:batchGet', route => route.abort())` / `page.unroute(...)` |
| `llevo el foco al calendario con el teclado` y `elijo con el teclado del … al …` | Tab hasta el primer día y luego Tab/Enter, sin clics |
| `la reserva tiene cargada la cabaña … del … al …` | Parámetros de la URL (hasta que exista la spec 004) |

También se ajusta `estoy en la página {string}` para comparar solo la **ruta** (sin `?parámetros` ni `#ancla`).

## Decisiones y alternativas descartadas

- **batchGet por mes** en lugar de `runQuery`: no necesita índice compuesto, no permite listar la colección y como mucho son 31 documentos.
- **Fechas como texto** en lugar de timestamps: sin problemas de zona horaria.
- **ViewModel en Dart puro y vista pura**: se prueban sin navegador; el componente `@client` solo los conecta.
- **Emulador también en el BDD** en lugar de simular Firestore con `page.route`: prueba la integración real (formato de `batchGet` y reglas). `page.route` solo se usa para simular la caída de red (criterio 8).
- **Sin `package:intl`**: una dependencia menos para 12 nombres de meses.

## Ajustes durante la implementación
- **El plan B de la fecha no hizo falta:** `page.clock.setFixedTime` sí controla `DateTime.now()` del Dart compilado a JavaScript. No hay ningún `?hoy=` ni ningún modo de prueba en el código de producción.
- `EvaluarSeleccion` recibe una `Seleccion` (entidad con la regla de cómo se eligen llegada y salida), en lugar de dos fechas sueltas.
- En el pre-render, el `@client` dibuja "Cargando…" y solo consulta Firestore en el navegador (`kIsWeb`), porque el servidor no tiene las dependencias de `di_cliente.dart`.
- `mesesHaciaAdelante` es un dato de `CatalogoCabanas` (`content/cabanas.json`, raíz), no de cada cabaña.
- `universal_web` pasa a ser dependencia directa (para `window.location` al continuar).
- `npm audit`: `tar` (alta) llega por `firebase-tools` y solo se corrige en `tar` 8. Es un riesgo aceptado para una herramienta de desarrollo; se documenta en `docs/seguridad.md`.

## Riesgos

- El emulador agrega unos 10–20 s al BDD y requiere Java. En el CI se resuelve con `setup-java`.
- El `@client` envía JavaScript a las páginas de las cabañas. El resto del sitio sigue siendo HTML estático.
- Si `page.clock` no afecta el reloj que usa Dart compilado a JS, el `Reloj` también lee una fecha opcional de `?hoy=` **solo cuando se compila para pruebas** (`--dart-define-client=PERMITIR_FECHA_DE_PRUEBA=true`). Es un plan B; se intenta primero sin él.
