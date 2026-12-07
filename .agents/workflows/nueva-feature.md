---
description: Ciclo completo SDD → BDD → TDD → PR para una feature nueva del sitio Tree Tops
---
# /nueva-feature

1. Pregunta al usuario qué feature quiere y busca si ya existe una carpeta en `specs/`.
2. Verifica que `git status` esté limpio y crea la rama `feature/NNN-<nombre>` desde `main` actualizado.
3. **SDD**: usa el skill `sdd-spec` para redactar `spec.md`. **Detente y pide aprobación.**
4. Genera `plan.md` y `tasks.md`. **Detente y pide aprobación.**
5. **BDD**: usa el skill `bdd-acceptance`. Escribe el `.feature` y los steps, ejecuta `npm run bdd` y muestra que falla (rojo).
6. Usa el skill `clean-feature` para crear la estructura.
7. **TDD**: usa el skill `tdd-cycle` para cada tarea de `tasks.md`, en orden.
8. Ejecuta `.\scripts\verificar.ps1` (formato, análisis, tests, build y BDD). Todo debe quedar en verde.
9. Haz push de la rama y abre el PR con `gh pr create --fill`, o indica al usuario que lo abra en GitHub. Incluye un enlace a la spec.
10. Resume lo hecho y lo pendiente (por ejemplo, contenido que falta de la familia).
