---
name: content-lodge
description: Cómo agregar o editar el contenido del lodge Tree Tops (textos, habitaciones, precios, actividades, contacto y fotos) en /content y web/images sin tocar la lógica. Úsalo cuando se pida cambiar un texto, un precio, una foto o un dato de contacto del sitio.
---
# Editar el contenido del lodge

El contenido vive separado del código (constitución, punto 7):

- Datos: `content/<feature>.json` (por ejemplo `content/home.json`, `content/habitaciones.json`). El formato de cada archivo lo define el `plan.md` de su spec.
- Fotos: `web/images/`, en `.webp`, con nombres descriptivos en minúsculas y con guiones (`cabana-arbol-exterior.webp`).

## Reglas

1. **No inventes contenido.** Precios, nombres, frases, fotos, teléfonos, correos y ubicaciones solo los aporta la familia. Si falta un dato, deja el valor `"PENDIENTE"` y avisa al usuario.
2. Antes de editar, lee el `plan.md` de la spec correspondiente para respetar el formato (claves, tipos, campos obligatorios).
3. Cada imagen necesita un texto alternativo (`alt`) que describa lo que se ve, no "foto" ni "imagen".
4. Fotos: ancho máximo 1920 px para la principal y 1200 px para el resto, formato `.webp`, calidad ~80. Ejemplo con `cwebp`: `cwebp -q 80 -resize 1920 0 original.jpg -o web/images/nombre.webp`.
5. Precios: número sin símbolo y moneda aparte (`"precio": 85, "moneda": "USD"`), para poder formatearlos y traducirlos.
6. Los textos de SEO (título de pestaña ≤ 60 caracteres, meta description ≤ 155) también viven en el JSON de cada página.
7. Si un cambio de contenido exige un campo nuevo, **no es solo contenido**: hay que actualizar la spec y el modelo de `data/` con TDD (skills `sdd-spec` y `tdd-cycle`).

## Al terminar

1. Comprueba que el JSON es válido (`dart analyze` no lo revisa; ejecuta los tests de `data/`, que lo leen).
2. Ejecuta `.\scripts\verificar.ps1`.
3. Commit con Conventional Commits: `docs(content): ...` para cambios de textos o fotos.
