# Plan 007 – Calendarios vinculados con Airbnb

Spec: [spec.md](spec.md)

## Domain (`lib/features/sincronizacion/domain`, Dart puro)
| Tipo | Nombre | Responsabilidad |
|---|---|---|
| Enum | `OrigenNoche` (`web`, `airbnb`) | De dónde viene una noche ocupada |
| Entidad | `ResumenSincronizacion` | Cabaña y cantidad de noches agregadas y liberadas |
| Repositorio (interfaz) | `CalendarioExternoRepository` | `nochesBloqueadas(cabanaId)` → `Set<Fecha>` |
| Repositorio (interfaz) | `OcupacionRepository` | `noches(cabanaId)` → `Map<Fecha, OrigenNoche>`; `aplicar(cabanaId, agregar:, quitar:)` |
| Caso de uso | `SincronizarCalendarioExterno` | Compara Airbnb con lo guardado: agrega las noches nuevas, libera las de Airbnb que ya no están y nunca toca las de la web ni las pasadas |

## Data (`lib/features/sincronizacion/data`)
| Tipo | Nombre | Fuente |
|---|---|---|
| Lector | `nochesDeIcal(texto)` | iCal (RFC 5545): `VEVENT` con `DTSTART`/`DTEND`; ignora `SUMMARY`, `DESCRIPTION` y demás |
| Repositorio (impl) | `CalendarioAirbnbHttp` | GET del enlace secreto de cada cabaña (`http`) |
| Repositorio (impl) | `OcupacionFirestore` | `ocupacion` en Firestore: `runQuery` por `cabanaId` y `commit` con crear (`exists: false`) y borrar |
| Cliente | `FirestoreRestClient` + `EliminarDocumento` | Se agrega el borrado al `commit` existente |

## Ejecutable y configuración
- `bin/sincronizar_airbnb.dart`: lee la configuración, recorre las cabañas de `content/cabanas.json`, sincroniza cada una, imprime el resumen y sale con código 1 si alguna falló.
- `lib/app/configuracion_sincronizacion.dart`: arma la configuración desde las variables de entorno y los argumentos (`--env-file`, `--emulador`, `--proyecto`). Variables: `AIRBNB_ICAL_<ID>`, `FIREBASE_PROJECT_ID`, `FIREBASE_SERVICE_ACCOUNT` (JSON) o `FIRESTORE_EMULATOR_HOST`.
- Producción: `googleapis_auth` obtiene el token OAuth de la cuenta de servicio (permiso `datastore`). Emulador: `Bearer owner`.

## Inyección de dependencias (`lib/app/di.dart`)
- `configurarSincronizacion(...)` registra los repositorios y el caso de uso. Lo llama solo el ejecutable; el sitio no lo usa.

## Modelo en Firestore
`ocupacion/{cabanaId}_{AAAA-MM-DD}` = `{cabanaId, fecha, origen: 'airbnb'}`. Las noches de la web siguen con `{cabanaId, fecha, reservaId}`. El calendario público (spec 003) solo lee `fecha`, así que no cambia.

## Workflow (`.github/workflows/sincronizar-airbnb.yml`)
- `schedule` cada hora y `workflow_dispatch`. Solo corre si existe la variable `FIREBASE_PROJECT_ID`.
- Los `schedule` de GitHub solo corren desde `main`: se activa al hacer merge.

## Decisiones y alternativas descartadas
- **GitHub Actions** en vez de Cloud Functions: no exige el plan Blaze y reutiliza el CI.
- **Mismo documento que la web** (`ocupacion/{cabaña}_{fecha}`): el calendario y la aprobación (precondición `exists: false`, spec 005) ya evitan la doble reserva sin cambiar nada.
- Si la web aprueba una noche justo entre la lectura y la escritura, el `commit` falla entero y se corrige en la siguiente hora.

## Riesgos
- Airbnb tarda en actualizar su iCal (hasta unas horas): puede haber una ventana corta con datos viejos.
- Los enlaces dan acceso a datos de huéspedes: si se filtran, se regeneran en Airbnb (*Exportar calendario* → nuevo enlace) y se actualizan los Secrets.
