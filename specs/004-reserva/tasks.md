# Tareas 004 – Solicitud de reserva

- **Estado:** Aprobado

Orden: reglas (rojo/verde) → BDD (rojo) → TDD de adentro hacia afuera → BDD (verde) → refactor.

## Preparación
- [x] Rama `feature/004-reserva` (rebasada sobre `feature/003-disponibilidad`)
- [x] Capacidad de las cabañas en `content/cabanas.json` (opción A: 4, 8 y 3)
- [x] `@firebase/rules-unit-testing` y `firebase` como devDependencies (versiones fijas) + `npm audit`

## Reglas de Firestore (TDD de reglas)
- [x] Tests en `firestore-tests/reglas.test.mjs` (crear válida; no leer, no actualizar, no estado distinto de pendiente, no campos extra, no < 5 noches, no huéspedes fuera de rango, no sin contacto, no escribir `ocupacion`) → rojo
- [x] Reglas de `reservas` en `firestore.rules` → verde
- [x] Script `npm run reglas`; agregarlo a `verificar.ps1` y al CI

## BDD
- [x] Quitar `@pendiente` y agregar `@emulador` a `features/reserva.feature`
- [x] Steps en `features/steps/reserva.steps.ts`; `npm run bdd:emulador` en rojo

## Domain
- [x] Test + impl: `ValidarSolicitud` (cada regla por campo)
- [x] Test + impl: `ParametrosReserva` (válidos, sin cabaña, cabaña inexistente, salida ≤ llegada, fechas pasadas, < mínimo)
- [x] Test + impl: `SolicitarReserva` (inválida, fechas ocupadas, éxito, fallo de red) con repositorios simulados

## Data
- [ ] Test + impl: `FirestoreRestClient.crearDocumento` (cuerpo del commit, éxito, ya existe, 403, red, timeout)
- [ ] Test + impl: `ReservaRepositoryFirestore`

## Presentation
- [ ] Test + impl: `FormularioReservaViewModel` (sin parámetros, errores, enviando, enviada, red caída conserva valores, fechas ocupadas, un solo envío con doble acción)
- [ ] Test de componente + impl: `FormularioReservaView` (labels, errores asociados, resumen y precio, botón enviando, confirmación)
- [ ] Impl: `FormularioReserva` (`@client`, foco al primer error), `ReservarPage`, ruta `/reservar`, `di_cliente.dart`

## Cierre
- [ ] `npm run reglas` y `npm run bdd:emulador` en verde
- [ ] `.\scripts\verificar.ps1` en verde
- [ ] PR abierto con enlace a la spec (auto-revisión documentada)
