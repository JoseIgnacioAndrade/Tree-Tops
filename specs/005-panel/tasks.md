# Tareas 005 – Panel de la familia

- **Estado:** Borrador (se aprueba junto con el [plan](plan.md))

Orden: reglas (rojo/verde) → BDD (rojo) → TDD de adentro hacia afuera → BDD (verde) → refactor.

## Preparación
- [x] Rama `feature/005-panel` (rebasada sobre `feature/004-reserva`)
- [ ] Emulador de Auth en `firebase.json` y `--only firestore,auth` en los scripts de npm y en el CI

## Reglas de Firestore (TDD de reglas)
- [ ] Tests de `reservas` (leer, listar, aprobar, rechazar), `ocupacion` (crear con `getAfter`, no sobrescribir ni borrar) y `admins` para visitante, cuenta sin acceso y familia → rojo
- [ ] Reglas con `esFamilia()` → verde

## BDD
- [ ] Quitar `@pendiente`, agregar `@emulador @panel` y los antecedentes con la fecha fija en `features/panel.feature`
- [ ] Datos `features/datos/panel.json` + hook `Before @panel` (cuentas de Auth, `admins`, solicitudes)
- [ ] Steps en `features/steps/panel.steps.ts` (y los helpers del calendario pasan a `features/soporte/`); `npm run bdd:emulador` en rojo

## Domain
- [ ] Test + impl: `IniciarSesionFamilia` (correcta, credenciales inválidas, sin acceso, errores de red)
- [ ] Test + impl: `ListarSolicitudes` (tres listas, pendientes ordenadas por llegada)
- [ ] Test + impl: `AprobarSolicitud` (éxito, conflicto con las noches ocupadas, solo pendientes, sesión expirada)
- [ ] Test + impl: `RechazarSolicitud`

## Data
- [ ] Refactor + tests: `FirestoreRestClient` con `token`, `consultar` y `commit` (`crearDocumento` sigue en verde)
- [ ] Test + impl: `FirebaseAuthRestClient` (cuerpo, éxito, cada código de error, red)
- [ ] Test + impl: `AutenticacionRepositoryFirebase` y `PanelRepositoryFirestore` (commit de aprobar con N noches, rechazar, conversión de documentos)

## Presentation
- [ ] Test + impl: `PanelViewModel` (inicio de sesión, sin acceso, listas, confirmar/cancelar, conflicto, rechazar, cerrar sesión, sesión expirada)
- [ ] Test de componente + impl: `InicioSesionView` y `PanelView` (etiquetas, `dl` por solicitud, diálogo, texto escapado)
- [ ] Impl: `PanelFamilia` (`@client`, foco y Escape), `PanelPage`, ruta `/panel`, `di_cliente.dart`

## Cierre
- [ ] Deploy del CI con `AUTH_URL` y `FIREBASE_API_KEY`; corregir la tabla de reglas en `docs/arquitectura.md`
- [ ] `npm run reglas` y `npm run bdd:emulador` en verde
- [ ] `.\scripts\verificar.ps1` en verde
- [ ] PR abierto con enlace a la spec (auto-revisión documentada)
