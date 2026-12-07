# Tareas 002 – Catálogo y detalle de las cabañas

- **Estado:** Borrador (se aprueba junto con el [plan](plan.md))

Orden: BDD (rojo) → TDD de adentro hacia afuera → BDD (verde) → refactor.

## Preparación
- [x] Rama `feature/002-cabanas` (rebasada sobre `feature/001-home`)
- [ ] `refactor:` mover `Imagen` y `Seo` a `lib/core/domain/` (los tests de la 001 siguen en verde)
- [ ] `content/cabanas.json` con las 3 cabañas (nombres, precios, estadía mínima; el resto `PENDIENTE`)
- [ ] Imágenes provisionales en `web/images/cabanas/`

## BDD
- [ ] Quitar `@pendiente` de `features/cabanas.feature`
- [ ] Steps nuevos en `features/steps/cabanas.steps.ts`; `npm run bdd` en rojo por la razón correcta

## Domain
- [ ] Test: `PrecioEstadia` rechaza valores ≤ 0
- [ ] Test: `Cabana` rechaza un id que no es slug, sin fotos o con estadía mínima < 1
- [ ] Test: `CatalogoCabanas` rechaza ids repetidos
- [ ] Implementación: `PrecioEstadia`, `Cabana`, `CatalogoCabanas`
- [ ] Test: `ObtenerCatalogoCabanas` y `ObtenerCabana` (existente → cabaña; inexistente → `null`) con un repositorio simulado
- [ ] Implementación: `CabanaRepository`, `ObtenerCatalogoCabanas`, `ObtenerCabana`

## Data
- [ ] Test: `CatalogoCabanasModel.fromJsonString` con `test/fixtures/cabanas.json` y error claro si falta un campo (con su ruta)
- [ ] Test: `content/cabanas.json` real es válido y tiene las 3 cabañas con sus precios
- [ ] Test: `CabanaRepositoryImpl` lee el archivo una sola vez (caché)
- [ ] Implementación: modelo, datasource y repositorio

## Presentation
- [ ] Test: `textoPrecio` y `textoCapacidad`
- [ ] Test de componente: `CabanaCard` (nombre enlazado al detalle, foto con `alt`, capacidad, precio)
- [ ] Test de componente: `CabanaDetalle` (descripción, capacidad, comodidades, precio, estadía mínima, fotos con `alt`, enlace a `#disponibilidad`)
- [ ] Implementación: formatos, `CabanaCard`, `CabanaDetalle`, `SeccionDisponibilidad`
- [ ] Implementación: `CabanasPage`, `CabanaDetallePage`, `NoEncontradaPage` con su `Document.head`
- [ ] Rutas generadas desde el catálogo en `lib/app/app.dart`; `main.server.dart` async; dependencias en `lib/app/di.dart`

## Cierre
- [ ] `npm run bdd` en verde (sin `@pendiente`)
- [ ] `.\scripts\verificar.ps1` en verde
- [ ] PR abierto con enlace a la spec (auto-revisión documentada: proyecto individual)
- [ ] Antes del merge a `main`: ningún `PENDIENTE` en `content/cabanas.json`
