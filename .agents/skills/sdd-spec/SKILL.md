---
name: sdd-spec
description: Crea o actualiza la especificación (spec.md, plan.md, tasks.md) de una feature del sitio Tree Tops siguiendo Spec-Driven Development. Úsalo siempre antes de implementar una feature, página o sección nueva, o cuando cambien los requisitos.
---
# Spec-Driven Development (SDD)

## Cuándo usarlo
- Se pide una feature, página o sección nueva.
- Cambian los requisitos de una feature existente.

## Pasos
1. Lee `specs/constitution.md` y `AGENTS.md`.
2. Busca el siguiente número libre en `specs/`, con 3 dígitos (`001`, `002`…), salvo que ya exista la carpeta de la feature.
3. Copia `specs/_plantilla/spec.md` a `specs/NNN-<feature>/spec.md` y complétalo:
   - Historias de usuario: "Como <rol> quiero <acción> para <beneficio>".
   - Criterios de aceptación en formato **Dado / Cuando / Entonces**. Deben ser observables en el navegador.
   - Contenido necesario: lista de lo que debe aportar la familia (textos, fotos, precios). **No inventes datos del lodge.** Si falta algo, ponlo en "Preguntas abiertas".
   - Deja `Estado: Borrador`.
4. **Detente y pide al usuario que revise la spec.** Solo cuando la apruebe, cambia a `Estado: Aprobada`.
5. Con la spec aprobada, crea `plan.md` desde `specs/_plantilla/plan.md`:
   - Entidades, interfaces de repositorio y casos de uso (domain).
   - Datasources y modelos (data), y su archivo en `content/`.
   - Rutas, páginas y componentes (presentation). Indica cuáles llevan `@client` y por qué.
   - Metadatos SEO de cada página.
6. Crea `tasks.md` desde `specs/_plantilla/tasks.md`, en este orden: escenarios BDD → tests de domain → domain → tests de data → data → tests de componentes → presentation → BDD en verde → refactor.
7. **Detente y pide aprobación del plan** antes de escribir código.

## Verificación
- Cada criterio de aceptación tendrá exactamente un escenario en `features/`.
- El plan respeta la constitución. Si algo la contradice, dilo explícitamente.
