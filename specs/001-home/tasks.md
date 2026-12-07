# Tareas 001 – Página de inicio

- **Estado:** Borrador (se aprueba junto con el [plan](plan.md))

Orden: BDD (rojo) → TDD de adentro hacia afuera → BDD (verde) → refactor.

## Preparación
- [ ] Rama `feature/001-home` desde `main`
- [ ] Borrar los ejemplos de Jaspr (`pages/home.dart`, `pages/about.dart`, `components/counter.dart`) y mover `app.dart` a `lib/app/` y `constants/theme.dart` a `lib/core/`
- [ ] `content/home.json` con los textos que aporte la familia (los que falten quedan en `PENDIENTE`)

## BDD
- [ ] Quitar `@pendiente` de `features/home.feature` y añadir los escenarios de los criterios 2 (frase) y 5 (título y meta description)
- [ ] Steps nuevos en `features/steps/home.steps.ts`; `npm run bdd` en rojo

## Domain
- [ ] Test: `Imagen` rechaza un `alt` vacío
- [ ] Implementación: entidades `ContenidoHome`, `Imagen`, `Seo`
- [ ] Test: `ObtenerContenidoHome` devuelve lo que entrega `HomeRepository` (mock con `mocktail`)
- [ ] Implementación: interfaz `HomeRepository` y caso de uso `ObtenerContenidoHome`

## Data
- [ ] Test: `ContenidoHomeModel.fromJson` con un JSON de ejemplo de `test/fixtures/home.json`
- [ ] Implementación: `ContenidoHomeModel`
- [ ] Test: `HomeRepositoryImpl` convierte el modelo del datasource en entidad
- [ ] Implementación: `HomeLocalDataSource` (lee `content/home.json`) y `HomeRepositoryImpl`

## Presentation
- [ ] Test de componente: `HeroSection` muestra título, frase, imagen con `alt` y enlace "Reservar" a `/cabanas`
- [ ] Implementación: `HeroSection`
- [ ] Implementación: `HomePage` con `Document.head(title:, meta: {'description': ...})`
- [ ] `CabanasPage` provisional (la reemplaza la spec 002)
- [ ] Rutas `/` y `/cabanas` registradas en `lib/app/app.dart`; dependencias en `lib/app/di.dart`

## Cierre
- [ ] `npm run bdd` en verde (sin `@pendiente`)
- [ ] `.\scripts\verificar.ps1` en verde
- [ ] PR abierto con enlace a la spec
- [ ] Antes del merge a `main`: ningún `PENDIENTE` en `content/home.json`
