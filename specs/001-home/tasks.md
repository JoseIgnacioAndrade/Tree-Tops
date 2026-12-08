# Tareas 001 – Página de inicio

- **Estado:** Aprobado

Orden: BDD (rojo) → TDD de adentro hacia afuera → BDD (verde) → refactor.

## Preparación
- [x] Rama `feature/001-home` desde `main`
- [x] Borrar los ejemplos de Jaspr (`pages/home.dart`, `pages/about.dart`, `components/counter.dart`) y mover `app.dart` a `lib/app/` y `constants/theme.dart` a `lib/core/`
- [x] `content/home.json` con los textos que aporte la familia (los que falten quedan en `PENDIENTE`)

## BDD
- [x] Quitar `@pendiente` de `features/home.feature` (los escenarios de los criterios 2 y 5 ya se habían agregado al aprobar la spec)
- [x] Steps nuevos en `features/steps/home.steps.ts`; `npm run bdd` en rojo

## Domain
- [x] Test: `Imagen` rechaza un `alt` vacío
- [x] Implementación: entidades `ContenidoHome`, `Imagen`, `Seo`
- [x] Test: `ObtenerContenidoHome` devuelve lo que entrega `HomeRepository` (mock con `mocktail`)
- [x] Implementación: interfaz `HomeRepository` y caso de uso `ObtenerContenidoHome`

## Data
- [x] Test: `ContenidoHomeModel.fromJson` con un JSON de ejemplo de `test/fixtures/home.json`
- [x] Implementación: `ContenidoHomeModel`
- [x] Test: `HomeRepositoryImpl` convierte el modelo del datasource en entidad
- [x] Implementación: `HomeLocalDataSource` (lee `content/home.json`) y `HomeRepositoryImpl`

## Presentation
- [x] Test de componente: `HeroSection` muestra título, frase, imagen con `alt` y enlace "Reservar" a `/cabanas`
- [x] Implementación: `HeroSection`
- [x] Implementación: `HomePage` con `Document.head(title:, meta: {'description': ...})`
- [x] `CabanasPage` provisional (la reemplaza la spec 002)
- [x] Rutas `/` y `/cabanas` registradas en `lib/app/app.dart`; dependencias en `lib/app/di.dart`

## Cierre
- [x] `npm run bdd` en verde (sin `@pendiente`)
- [x] `.\scripts\verificar.ps1` en verde
- [ ] PR abierto con enlace a la spec
- [ ] Antes del merge a `main`: ningún `PENDIENTE` en `content/home.json`
