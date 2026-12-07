# Tareas 005 – Panel de la familia

- **Estado:** Aprobado

Orden: reglas (rojo/verde) → BDD (rojo) → TDD de adentro hacia afuera → BDD (verde) → refactor.

## Preparación
- [x] Rama `feature/005-panel` (rebasada sobre `feature/004-reserva`)
- [x] Emulador de Auth en `firebase.json` y `--only firestore,auth` en los scripts de npm y en el CI

## Reglas de Firestore (TDD de reglas)
- [x] Tests de `reservas` (leer, listar, aprobar, rechazar), `ocupacion` (crear con `getAfter`, no sobrescribir ni borrar) y `admins` para visitante, cuenta sin acceso y familia → rojo
- [x] Reglas con `esFamilia()` → verde

## BDD
- [x] Quitar `@pendiente`, agregar `@emulador @panel` y los antecedentes con la fecha fija en `features/panel.feature`
- [x] Datos `features/datos/panel.json` + hook `Before @panel` (cuentas de Auth, `admins`, solicitudes)
- [x] Steps en `features/steps/panel.steps.ts` (y los helpers del calendario pasan a `features/soporte/`); `npm run bdd:emulador` en rojo

## Domain
- [x] Test + impl: `IniciarSesionFamilia` (correcta, credenciales inválidas, sin acceso, errores de red)
- [x] Test + impl: `ListarSolicitudes` (tres listas, pendientes ordenadas por llegada)
- [x] Test + impl: `AprobarSolicitud` (éxito, conflicto con las noches ocupadas, solo pendientes, sesión expirada)
- [x] Test + impl: `RechazarSolicitud`

## Data
- [x] Refactor + tests: `FirestoreRestClient` con `token`, `consultar` y `commit` (`crearDocumento` sigue en verde)
- [x] Test + impl: `FirebaseAuthRestClient` (cuerpo, éxito, cada código de error, red)
- [x] Test + impl: `AutenticacionRepositoryFirebase` y `PanelRepositoryFirestore` (commit de aprobar con N noches, rechazar, conversión de documentos)

## Presentation
- [x] Test + impl: `PanelViewModel` (inicio de sesión, sin acceso, listas, confirmar/cancelar, conflicto, rechazar, cerrar sesión, sesión expirada)
- [x] Test de componente + impl: `InicioSesionView` y `PanelView` (etiquetas, `dl` por solicitud, diálogo, texto escapado)
- [x] Impl: `PanelFamilia` (`@client`, foco y Escape), `PanelPage`, ruta `/panel`, `di_cliente.dart`

## Cierre
- [x] Deploy del CI con `AUTH_URL` y `FIREBASE_API_KEY`; corregir la tabla de reglas en `docs/arquitectura.md`
- [x] `npm run reglas` y `npm run bdd:emulador` en verde
- [ ] `.\scripts\verificar.ps1` en verde
- [ ] PR abierto con enlace a la spec (auto-revisión documentada)
