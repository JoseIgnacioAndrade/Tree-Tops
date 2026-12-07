# Tareas 003 – Consulta de disponibilidad

- **Estado:** Aprobado

Orden: infraestructura → BDD (rojo) → TDD de adentro hacia afuera → BDD (verde) → refactor.

## Preparación e infraestructura
- [x] Rama `feature/003-disponibilidad` (rebasada sobre `feature/002-cabanas`)
- [x] `firebase-tools` como devDependency; `firebase.json` con el emulador de Firestore en el puerto 8085
- [x] `firestore.rules` inicial (`ocupacion`: solo `get`)
- [x] `features/datos/ocupacion.json` y hook `Before` que reinicia y carga el emulador; `workers: 1`
- [x] Script `bdd:emulador`; actualizar `verificar.ps1` y `ci.yml` (setup-java + dart-define)
- [x] `mesesHaciaAdelante: 12` en `content/cabanas.json`
- [x] `package:http` como dependencia directa
- [x] `docs/arquitectura.md`: fecha como texto, batchGet y dos composition roots; `AGENTS.md`: `di_cliente.dart`

## BDD
- [x] Quitar `@pendiente` de `features/disponibilidad.feature`
- [x] Steps en `features/steps/disponibilidad.steps.ts`; ajustar `estoy en la página` (solo la ruta)
- [x] `npm run bdd:emulador` en rojo por la razón correcta

## Domain (core)
- [x] Test + impl: `Fecha` (parse, formato, siguiente, comparación, días entre fechas, fechas inválidas)
- [x] Test + impl: `RangoFechas` (noches, cadaNoche, rechaza salida ≤ llegada)
- [x] Test + impl: `Mes` (días, siguiente/anterior, cambio de año)
- [x] Impl: `Result<T>`, `FalloDisponibilidad`, `Reloj`

## Domain (disponibilidad)
- [x] Test + impl: `EvaluarSeleccion` (todos los estados: vacía, solo llegada, válida, menor que el mínimo, con noches ocupadas, salida antes de llegada, fecha pasada)
- [x] Test + impl: `ConsultarDisponibilidad` con un repositorio simulado

## Data
- [x] Test + impl: `FirestoreRestClient.batchGet` (found/missing, 500, error de red, timeout) con `MockClient`
- [x] Test + impl: `DisponibilidadRepositoryFirestore` (ids del mes y conversión a fechas)
- [x] Impl: `RelojDelSistema`

## Presentation
- [x] Test + impl: `formatos_fecha` ("enero 2027", "20/01/2027", "20 de enero de 2027")
- [x] Test + impl: `DisponibilidadViewModel` (cargar, navegar con límites, seleccionar, mensajes, reintentar, URL de reserva, rango entre dos meses)
- [x] Test de componente + impl: `CalendarioView` (ocupada en texto, pasados `disabled`, `aria-label`, botones activos/desactivados, `aria-live`)
- [x] Impl: `DisponibilidadCalendario` (`@client`) dentro de `SeccionDisponibilidad`; `di_cliente.dart` y `main.client.dart`

## Cierre
- [x] `npm run bdd:emulador` en verde (sin `@pendiente`)
- [x] `.\scripts\verificar.ps1` en verde
- [ ] PR abierto con enlace a la spec (auto-revisión documentada)
