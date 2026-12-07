# Tareas 003 – Consulta de disponibilidad

- **Estado:** Borrador (se aprueba junto con el [plan](plan.md))

Orden: infraestructura → BDD (rojo) → TDD de adentro hacia afuera → BDD (verde) → refactor.

## Preparación e infraestructura
- [x] Rama `feature/003-disponibilidad` (rebasada sobre `feature/002-cabanas`)
- [ ] `firebase-tools` como devDependency; `firebase.json` con el emulador de Firestore en el puerto 8085
- [ ] `firestore.rules` inicial (`ocupacion`: solo `get`)
- [ ] `features/datos/ocupacion.json` y hook `Before` que reinicia y carga el emulador; `workers: 1`
- [ ] Script `bdd:emulador`; actualizar `verificar.ps1` y `ci.yml` (setup-java + dart-define)
- [ ] `mesesHaciaAdelante: 12` en `content/cabanas.json`
- [ ] `package:http` como dependencia directa
- [ ] `docs/arquitectura.md`: fecha como texto, batchGet y dos composition roots; `AGENTS.md`: `di_cliente.dart`

## BDD
- [ ] Quitar `@pendiente` de `features/disponibilidad.feature`
- [ ] Steps en `features/steps/disponibilidad.steps.ts`; ajustar `estoy en la página` (solo la ruta)
- [ ] `npm run bdd:emulador` en rojo por la razón correcta

## Domain (core)
- [ ] Test + impl: `Fecha` (parse, formato, siguiente, comparación, días entre fechas, fechas inválidas)
- [ ] Test + impl: `RangoFechas` (noches, cadaNoche, rechaza salida ≤ llegada)
- [ ] Test + impl: `Mes` (días, siguiente/anterior, cambio de año)
- [ ] Impl: `Result<T>`, `FalloDisponibilidad`, `Reloj`

## Domain (disponibilidad)
- [ ] Test + impl: `EvaluarSeleccion` (todos los estados: vacía, solo llegada, válida, menor que el mínimo, con noches ocupadas, salida antes de llegada, fecha pasada)
- [ ] Test + impl: `ConsultarDisponibilidad` con un repositorio simulado

## Data
- [ ] Test + impl: `FirestoreRestClient.batchGet` (found/missing, 500, error de red, timeout) con `MockClient`
- [ ] Test + impl: `DisponibilidadRepositoryFirestore` (ids del mes y conversión a fechas)
- [ ] Impl: `RelojDelSistema`

## Presentation
- [ ] Test + impl: `formatos_fecha` ("enero 2027", "20/01/2027", "20 de enero de 2027")
- [ ] Test + impl: `DisponibilidadViewModel` (cargar, navegar con límites, seleccionar, mensajes, reintentar, URL de reserva, rango entre dos meses)
- [ ] Test de componente + impl: `CalendarioView` (ocupada en texto, pasados `disabled`, `aria-label`, botones activos/desactivados, `aria-live`)
- [ ] Impl: `DisponibilidadCalendario` (`@client`) dentro de `SeccionDisponibilidad`; `di_cliente.dart` y `main.client.dart`

## Cierre
- [ ] `npm run bdd:emulador` en verde (sin `@pendiente`)
- [ ] `.\scripts\verificar.ps1` en verde
- [ ] PR abierto con enlace a la spec (auto-revisión documentada)
