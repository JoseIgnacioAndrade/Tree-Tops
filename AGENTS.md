# Tree Tops Web – Reglas del agente

Proyecto: sitio web del lodge familiar **"Tree Tops"**. Dart + **Jaspr** en modo **static** con rutas **multi-page**.
Idioma de la interfaz: español (preparado para inglés). Nombres en el código: inglés o español, pero consistentes dentro de cada feature.
Documentación actual de Jaspr para consultar: https://jaspr.site/llms.txt. Para la sintaxis de Jaspr, usa también los skills `jaspr-*` de `.agents/skills/`.

## Metodología (obligatoria, en este orden)
1. **SDD**: no escribas código de producción sin una spec **aprobada** en `specs/NNN-<feature>/spec.md` (campo `Estado: Aprobada`). Usa el skill `sdd-spec`.
2. **BDD**: cada criterio de aceptación de la spec es un escenario en `features/<feature>.feature` (Gherkin, `# language: es`). Usa el skill `bdd-acceptance`.
3. **TDD**: rojo → verde → refactor. Primero el test que falla, luego el código mínimo, luego el refactor. Usa el skill `tdd-cycle`.
4. Una rama y un Pull Request por feature: `feature/NNN-<nombre>`. El CI debe estar en verde.
5. Si algo de la spec es ambiguo, **pregunta**; no inventes contenido del lodge (precios, nombres, fotos, datos de contacto).

## Arquitectura (Clean Architecture + SOLID)
- Estructura: `lib/features/<f>/{domain,data,presentation}` y lo compartido en `lib/core/`.
- `domain` es **Dart puro**: entidades, interfaces de repositorio y casos de uso. Nunca importa `package:jaspr` ni nada de `data`.
- `data` implementa las interfaces de `domain`. El contenido (cabañas, textos) viene de `content/`; las reservas y la ocupación, de **Cloud Firestore por REST** (`package:http`, con `http.Client` inyectado para pruebas). Ver `docs/arquitectura.md`.
- Los casos de uso devuelven `Result<T>` (`Exito`/`Fallo`); no lances excepciones entre capas.
- Interactividad con MVVM: un ViewModel en Dart puro por cada componente `@client`, con estado `sealed`.
- `presentation` (páginas y componentes Jaspr) depende solo de **casos de uso**.
- Un caso de uso = una clase con un único método `call()`.
- La inyección de dependencias se hace solo en los composition roots (con `get_it`): `lib/app/di.dart` para el build (servidor, puede usar `dart:io`) y `lib/app/di_cliente.dart` para los componentes `@client` (navegador, nunca `dart:io`).
- Las fechas de estadía son `Fecha` (`AAAA-MM-DD`, sin hora), nunca `DateTime` con hora.
- Componentes: `StatelessComponent` por defecto. Usa `@client` solo en componentes interactivos, lo más abajo posible del árbol.

## Calidad
- Antes de dar una tarea por terminada, ejecuta `dart format .`, `dart analyze`, `dart test`, `jaspr build` y `npm run bdd`. Todo en verde (o `.\scripts\verificar.ps1`).
- Accesibilidad: `alt` en todas las imágenes, encabezados en orden (un `h1` por página), contraste AA y navegación con teclado.
- SEO: cada página define `Document.head(title: ..., meta: {'description': ...})`.
- Imágenes optimizadas (`.webp`) en `web/images/`.
- Commits con Conventional Commits: `test:`, `feat:`, `fix:`, `refactor:`, `docs:`, `chore:`, `ci:`.

## Al terminar una tarea
- Marca la casilla en `specs/NNN-<feature>/tasks.md`.
- Resume qué cambió y qué falta.
- Nunca hagas push a `main` directamente ni borres archivos sin pedir confirmación.
