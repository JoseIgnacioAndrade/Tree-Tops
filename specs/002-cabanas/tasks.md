# Tareas 002 – Catálogo y detalle de las cabañas

- **Estado:** Aprobado

Orden: BDD (rojo) → TDD de adentro hacia afuera → BDD (verde) → refactor.

## Preparación
- [x] Rama `feature/002-cabanas` (rebasada sobre `feature/001-home`)
- [x] `refactor:` mover `Imagen` y `Seo` a `lib/core/domain/` (los tests de la 001 siguen en verde)
- [x] `content/cabanas.json` con las 3 cabañas (nombres, precios, estadía mínima; el resto `PENDIENTE`)
- [x] Imágenes provisionales en `web/images/cabanas/`

## BDD
- [x] Quitar `@pendiente` de `features/cabanas.feature`
- [x] Steps nuevos en `features/steps/cabanas.steps.ts`; `npm run bdd` en rojo por la razón correcta

## Domain
- [x] Test: `PrecioEstadia` rechaza valores ≤ 0
- [x] Test: `Cabana` rechaza un id que no es slug, sin fotos o con estadía mínima < 1
- [x] Test: `CatalogoCabanas` rechaza ids repetidos
- [x] Implementación: `PrecioEstadia`, `Cabana`, `CatalogoCabanas`
- [x] Test: `ObtenerCatalogoCabanas` y `ObtenerCabana` (existente → cabaña; inexistente → `null`) con un repositorio simulado
- [x] Implementación: `CabanaRepository`, `ObtenerCatalogoCabanas`, `ObtenerCabana`

## Data
- [x] Test: `CatalogoCabanasModel.fromJsonString` con `test/fixtures/cabanas.json` y error claro si falta un campo (con su ruta)
- [x] Test: `content/cabanas.json` real es válido y tiene las 3 cabañas con sus precios
- [x] Test: `CabanaRepositoryImpl` lee el archivo una sola vez (caché)
- [x] Implementación: modelo, datasource y repositorio

## Presentation
- [x] Test: `textoPrecio` y `textoCapacidad`
- [x] Test de componente: `CabanaCard` (nombre enlazado al detalle, foto con `alt`, capacidad, precio)
- [x] Test de componente: `CabanaDetalle` (descripción, capacidad, comodidades, precio, estadía mínima, fotos con `alt`, enlace a `#disponibilidad`)
- [x] Implementación: formatos, `CabanaCard`, `CabanaDetalle`, `SeccionDisponibilidad`
- [x] Implementación: `CabanasPage`, `CabanaDetallePage`, `NoEncontradaPage` con su `Document.head`
- [x] Rutas generadas desde el catálogo en `lib/app/app.dart`; `main.server.dart` async; dependencias en `lib/app/di.dart`

## Cierre
- [x] `npm run bdd` en verde (sin `@pendiente`)
- [x] `.\scripts\verificar.ps1` en verde
- [ ] PR abierto con enlace a la spec (auto-revisión documentada: proyecto individual)
- [ ] Antes del merge a `main`: ningún `PENDIENTE` en `content/cabanas.json`
