# Constitución – Tree Tops Web

Principios no negociables del proyecto. Toda spec, plan y PR debe respetarlos.

1. **Spec primero.** Nada se implementa sin una spec con `Estado: Aprobada`.
2. **Test primero.** No hay código de producción sin un test que falle antes (TDD).
3. **Aceptación ejecutable.** Cada criterio de aceptación es un escenario Gherkin que corre en el CI (BDD).
4. **Clean Architecture.** `domain` no depende de frameworks; las dependencias apuntan hacia adentro.
5. **SOLID.** Una responsabilidad por clase; se depende de abstracciones, no de implementaciones.
6. **main siempre desplegable.** Todo entra por Pull Request con el CI en verde.
7. **Contenido separado del código.** Textos, precios y fotos viven en `content/` y `web/images/`.
8. **Rendimiento y SEO.** Objetivo: Lighthouse ≥ 90 en Performance, Accesibilidad, Buenas prácticas y SEO.
9. **Accesible para todos.** WCAG 2.1 AA como mínimo.
10. **Datos reales.** No se publica información del lodge que la familia no haya confirmado.
