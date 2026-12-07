# Spec 002 – Catálogo y detalle de las cabañas

- **Estado:** Aprobada
- **Rama:** `feature/002-cabanas`
- **Ruta(s):** `/cabanas`, `/cabanas/<id>`

## Problema / objetivo
El lodge tiene **3 cabañas**: **Casa del Árbol**, **Casa de Piedra** y **Cabaña Ilaló**. Antes de reservar, el huésped necesita compararlas: cómo son, cuántas personas caben, qué incluyen y cuánto cuestan. Hoy eso solo se sabe preguntando. Cada cabaña necesita una página propia que se pueda compartir por WhatsApp y que aparezca en buscadores.

## Usuarios
- Huésped potencial (nacional / extranjero)
- Agencias de viaje

## Historias de usuario
- Como huésped potencial quiero ver las 3 cabañas y sus precios en una sola página para compararlas rápidamente.
- Como huésped potencial quiero abrir el detalle de una cabaña para ver sus fotos, su capacidad y lo que incluye.
- Como huésped potencial quiero ir desde una cabaña a consultar su disponibilidad para no tener que buscarla de nuevo.
- Como familia quiero cambiar los textos y las fotos de las cabañas sin tocar el código.

## Criterios de aceptación
1. **Dado** que abro `/cabanas`, **entonces** veo el título principal "Cabañas".
2. **Dado** que abro `/cabanas`, **entonces** veo **3** cabañas y cada una muestra su nombre, una foto con texto alternativo, su capacidad ("Hasta N huéspedes") y su precio ("$<precio> por 5 noches"): Casa del Árbol $405, Casa de Piedra $495 y Cabaña Ilaló $350.
3. **Dado** que estoy en `/cabanas`, **cuando** hago clic en el nombre de una cabaña, **entonces** llego a `/cabanas/<id>` y el título principal es el nombre de esa cabaña.
4. **Dado** que abro el detalle de una cabaña, **entonces** veo su descripción, su capacidad, su lista de comodidades, su precio ("$<precio> por 5 noches"), el aviso "Estadía mínima: 5 noches" y todas sus fotos, cada una con texto alternativo.
5. **Dado** que abro el detalle de una cabaña, **cuando** hago clic en "Consultar disponibilidad", **entonces** llego a la sección de disponibilidad de esa cabaña (spec 003).
6. **Dado** que abro `/cabanas/<id>` con un id que no existe, **entonces** veo un mensaje de página no encontrada y un enlace para volver a "Cabañas".
7. **Dado** que abro el detalle de una cabaña, **entonces** el título de la pestaña y la meta description son los de esa cabaña, tomados de `content/cabanas.json`.
8. **Dado** que estoy en cualquier página del sitio, **cuando** abro el menú de navegación, **entonces** veo el enlace "Cabañas".

## Requisitos no funcionales
- Las páginas se pre-renderizan (son HTML estático, sin `@client`).
- Los precios se guardan en `content/cabanas.json` como **total por 5 noches** en dólares (USD), y la estadía mínima como un dato del contenido (`estadiaMinimaNoches: 5`), no fijo en el código. Los datos de las cabañas viven en `content/cabanas.json` y las fotos en `web/images/` (`.webp`). Si se cambia el contenido, no cambia el código.
- Hay un solo `h1` por página, los encabezados siguen un orden y todo se puede recorrer con el teclado.

## Contenido necesario (lo aporta la familia)
- [x] Nombres: Casa del Árbol, Casa de Piedra, Cabaña Ilaló
- [x] Precio total por 5 noches (USD): Casa del Árbol $405 · Casa de Piedra $495 · Cabaña Ilaló $350
- [x] Estadía mínima: 5 noches (las tres cabañas)
- [ ] Descripción de cada cabaña (2–4 oraciones)
- [x] Capacidad máxima de huéspedes de cada cabaña: Casa del Árbol 4, Casa de Piedra 8, Cabaña Ilaló 3
- [ ] Comodidades de cada cabaña (camas, baño, cocina, vista, etc.)
- [ ] 3–6 fotos por cabaña (horizontales, mín. 1600 px de ancho)

## SEO
- `/cabanas` – Título: "Cabañas – Tree Tops Lodge" · Meta description: en `content/cabanas.json` (`PENDIENTE` hasta tener el texto)
- `/cabanas/<id>` – Título: "<nombre de la cabaña> – Tree Tops Lodge" · Meta description: un campo `metaDescripcion` por cabaña en `content/cabanas.json` (≤ 155 caracteres)

## Fuera de alcance
- Consultar la disponibilidad (spec 003) y reservar (spec 004).
- Reseñas, tours 360° y la versión en inglés.

## Decisiones (antes: preguntas abiertas)
- **Más de 5 noches:** el sitio muestra solo el precio de 5 noches. En las estadías más largas se informa "La familia te confirmará el precio total" (spec 004). No se calcula un proporcional.
- **Temporadas:** hay un precio único por cabaña. Si en el futuro cambia por temporada, será una spec nueva.
- **Ids de las URL:** `casa-del-arbol`, `casa-de-piedra` y `cabana-ilalo`.
- **Contenido faltante** (descripción, capacidad, comodidades, fotos, meta descriptions): queda como `PENDIENTE` en `content/cabanas.json`, con imágenes de relleno en `web/images/` que tienen un `alt` descriptivo ("Foto pendiente de la Casa del Árbol"). Mientras la capacidad sea `PENDIENTE`, la tarjeta muestra "Capacidad por confirmar". Los escenarios BDD comprueban la estructura (que exista un nombre, una foto con `alt` y un precio) y no textos que todavía no existen.
