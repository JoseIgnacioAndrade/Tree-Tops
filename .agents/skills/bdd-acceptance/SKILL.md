---
name: bdd-acceptance
description: Convierte los criterios de aceptación de una spec aprobada en escenarios Gherkin en español y sus steps de Playwright (playwright-bdd), y los ejecuta contra el sitio. Úsalo después de aprobar una spec y antes de escribir código de producción.
---
# BDD con Gherkin en español + playwright-bdd

## Archivos
- Escenarios: `features/<feature>.feature`, que empiezan con `# language: es`.
- Steps: `features/steps/<feature>.steps.ts`. Los steps compartidos van en `features/steps/comunes.steps.ts`.
- Configuración: `playwright.config.ts`. Excluye los escenarios con la etiqueta `@pendiente`.

## Pasos
1. Lee `specs/NNN-<feature>/spec.md`. Cada criterio de aceptación = **un** `Escenario:`.
2. Palabras clave: `Característica`, `Antecedentes`, `Escenario`, `Esquema del escenario` con `Ejemplos`, `Dado`, `Cuando`, `Entonces`, `Y`, `Pero`.
3. Escribe los pasos desde el punto de vista del visitante, sin detalles técnicos: "Cuando hago clic en "Reservar"", no "click en #btn-1".
4. Reutiliza primero los steps de `comunes.steps.ts`. Crea steps nuevos con `createBdd()` de `playwright-bdd`.
5. Localiza elementos por rol y texto accesible (`getByRole`, `getByText`, `getByAltText`), nunca por clases CSS. Así los tests también verifican la accesibilidad.
6. Si la feature aún no está implementada, marca la `Característica` con `@pendiente` mientras trabajas en la rama. Quita la etiqueta al empezar el ciclo TDD para ver el **rojo**.
7. Ejecuta `npm run bdd`. Al inicio debe fallar (rojo) por la razón correcta: falta la funcionalidad, no un error de sintaxis.

## Al cerrar la feature
- Ningún escenario de la feature conserva `@pendiente`.
- `npm run bdd` en verde.
