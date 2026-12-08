# Spec 006 – Presentación visual y página de inicio atractiva

- **Estado:** Aprobada (2026-12-07: el autor eligió la variante "oscura y elegante")
- **Rama:** `feature/006-presentacion`
- **Ruta(s):** `/` (rediseño completo); `/cabanas`, `/cabanas/{id}`, `/reservar`, `/panel` (mismo estilo visual)

## Problema / objetivo
El sitio funciona, pero se ve **plano y genérico**: fondo blanco, fuente Roboto, un menú azul y la foto debajo del título. No transmite lo que vende Tree Tops: **dormir entre árboles, naturaleza y privacidad a 35 minutos de Quito**. La página de inicio es la primera impresión (llega desde Google, Instagram o WhatsApp) y debe dar ganas de quedarse y reservar en pocos segundos.

## Usuarios
- Huésped potencial que llega por primera vez, casi siempre desde el celular.
- La familia, que quiere un sitio del que sentirse orgullosa.

## Historias de usuario
- Como huésped potencial quiero ver de inmediato una foto grande del lugar y entender qué es Tree Tops, para decidir si me interesa.
- Como huésped potencial quiero ver las tres cabañas con foto, capacidad y precio desde la página de inicio, para compararlas sin buscar.
- Como huésped potencial quiero un botón claro para ver la disponibilidad y reservar.

## Propuesta de diseño
Identidad visual **oscura y elegante** ("lodge de bosque"), elegida por el autor entre tres opciones (bosque cálido, oscura y elegante, clara y minimalista):

| Elemento | Propuesta |
|---|---|
| Colores | Fondo verde casi negro, superficies verde oscuro, texto crema y acentos **dorados** (botones, enlaces, detalles y bordes finos de las fotos). Todo con contraste AA, incluidos los colores de error, del calendario y del panel. |
| Tipografía | Títulos con una serif clásica (**Cormorant Garamond**) y texto con una sans legible (**Inter**). |
| Encabezado | Barra oscura fija arriba con el nombre del lodge y el menú (Inicio, Cabañas). Usable con teclado y en celular. |
| Formas | Esquinas redondeadas, sombras suaves en tarjetas, fotos grandes. Animaciones mínimas y desactivadas si el usuario pide "reducir movimiento". |

**Página de inicio, de arriba abajo:**
1. **Portada a pantalla completa:** las fotos de las cabañas se van turnando de fondo (fundido cada 6 s, con un control para pausarlas y fijas si el usuario pidió reducir el movimiento), con un velo oscuro, `h1` "Tree Tops", la frase del lodge (mientras siga `PENDIENTE`, se muestra la ubicación) y dos botones: "Reservar" (a `/cabanas`, como en la spec 001) y "Conocer las cabañas" (baja a la sección de cabañas).
2. **Franja de datos rápidos:** ubicación (p. ej. "A 35 minutos de Quito"), número de cabañas y estadía mínima. Se calculan del contenido; no se escriben a mano.
3. **Presentación del lodge:** texto de presentación junto a una foto.
4. **Nuestras cabañas:** una tarjeta por cabaña con foto grande, nombre (enlace a su página), capacidad y precio por 5 noches.
5. **Llamado final:** "¿Listo para dormir entre árboles?" con botón a las cabañas.
6. **Pie de página:** nombre del lodge, enlaces a Inicio y Cabañas, y el año.

Las demás páginas **no cambian su funcionamiento**: solo heredan colores, tipografía, encabezado y pie. El catálogo y el detalle reciben tarjetas y fotos con el nuevo estilo.

## Criterios de aceptación
<!-- Cada uno se convierte en un Escenario en features/presentacion.feature -->
1. **Dado** que abro `/`, **entonces** veo un único `h1` "Tree Tops" (desde el 2026-12-07 se ve como el logo del lodge; el nombre sigue como texto para lectores de pantalla y buscadores), debajo la frase del lodge (o la ubicación si la frase sigue `PENDIENTE`) y los enlaces "Reservar" (a `/cabanas`) y "Conocer las cabañas" (a la sección "Nuestras cabañas").
2. **Dado** que abro `/`, **entonces** veo la sección "Nuestras cabañas" con una tarjeta por cada cabaña de `content/cabanas.json`, cada una con su foto (con `alt`), su nombre como enlace a `/cabanas/{id}`, su capacidad y su precio.
3. **Dado** que abro `/`, **entonces** veo la ubicación del lodge, la cantidad de cabañas ("3 cabañas") y la estadía mínima ("Desde 5 noches"), en una línea bajo el título de la portada. La ubicación no se repite si ya es el subtítulo.
4. **Dado** que abro cualquier página, **entonces** veo el pie de página con enlaces a Inicio y Cabañas.
5. **Dado** que abro `/` en un celular (375 px de ancho), **entonces** no hay desplazamiento horizontal y el menú se puede usar.
6. **Dado** que navego con el teclado, **entonces** todos los enlaces y botones muestran el foco y siguen un orden lógico.
7. **Dado** que abro `/`, `/cabanas` o `/cabanas/casa-del-arbol`, **entonces** la revisión automática de accesibilidad (axe) no encuentra problemas de contraste ni de estructura.
8. Los escenarios BDD de las specs 001 a 005 siguen pasando sin cambios en su comportamiento.
9. **Dado** que abro `/`, **entonces** la portada muestra la primera foto de cada cabaña, una tras otra, cada una con su `alt`; **cuando** marco "Pausar fotos" (un botón con ícono en la esquina de la portada, con ese nombre para lectores de pantalla), **entonces** dejan de cambiar (WCAG 2.2.2).
10. **Dado** que el usuario pidió "reducir el movimiento" en su sistema, **entonces** la portada muestra una sola foto fija.
11. **Dado** que abro cualquier página, **entonces** el encabezado muestra el logo del lodge (con `alt`) como enlace al inicio, y la pestaña del navegador usa el logo como ícono.
12. **Dado** que abro `/` en escritorio, **entonces** el texto de la portada (logo, subtítulo, datos y botones) queda a la izquierda y las fotos a la derecha, en un marco con forma de arco; **dado** que la abro en un celular, **entonces** las fotos van arriba y el texto debajo. El texto nunca va sobre la foto.

## Contenido necesario (lo aporta la familia)
- [x] Casa del Árbol: descripción y una foto (entregadas el 2026-12-07)
- [x] Casa de Piedra y Cabaña Ilaló: descripción y fotos
- [x] Comodidades de cada cabaña (entregadas el 2026-12-07)
- [ ] Inicio: frase corta (eslogan), texto de presentación del lodge, ubicación y **foto principal** horizontal
- [x] Logo provisional (entregado el 2026-12-07; se reemplaza con `node scripts/logo.mjs <imagen>`)
- [ ] Opcional: logo definitivo

## SEO
- Título de la página de inicio: viene de `content/home.json` (≤ 60 caracteres).
- Meta description (≤ 155 caracteres): viene de `content/home.json`.
- Las fotos van en `.webp`, con `aspect-ratio` fijo en las tarjetas para evitar saltos de diseño, y las que no están en la portada con `loading="lazy"`.

## Fuera de alcance
- Versión en inglés.
- Galería con carrusel o pantalla completa (se puede agregar cuando haya varias fotos por cabaña).
- Mapa interactivo y datos de contacto (no hay datos todavía).
- Cambios en la lógica de disponibilidad, reserva o panel.
- Ocultar los textos `PENDIENTE` en general: los escenarios de la spec 002 exigen ver descripción y comodidades, y la regla de "sin `PENDIENTE` antes de publicar" sigue vigente.

## Decisiones (2026-12-07)
- Estilo: **oscuro y elegante** (elegido por el autor).
- Presentación del lodge y ubicación del inicio: se toman de la descripción de la Casa del Árbol ("Estamos ubicados a tan solo 35 minutos de Quito…"), con autorización del autor, hasta que llegue un texto propio del inicio.
- Foto de portada: ~~la de la Casa del Árbol~~ → por pedido del autor, la portada **rota entre la primera foto de cada cabaña** (criterios 9 y 10). La foto de `content/home.json` queda como respaldo si el catálogo no tuviera fotos. Sin JavaScript: animación CSS y una casilla nativa para pausar.

- Logo (criterio 11): el autor entregó un logo provisional circular. Se recorta al círculo con el borde transparente (`scripts/logo.mjs`) y se usa en el encabezado, el pie y el ícono de la pestaña.

- Portada más limpia (2026-12-07, pedido del autor): el logo reemplaza al texto grande "Tree Tops" (que ya está en la cabecera), "Pausar fotos" pasa a ser un ícono ⏸/▶ en la esquina y los datos rápidos van en una línea bajo el título en lugar de una franja aparte.

- Portada dividida, "opción A" (2026-12-07, elegida por el autor entre la A y la C con capturas): las fotos actuales (960–1400 px, una vertical) se ven borrosas y mal recortadas a pantalla completa. En un marco de media pantalla se ven nítidas y completas, y el texto queda sobre fondo liso. Si llegan fotos horizontales de 1920 px o más, se puede volver a evaluar la portada a pantalla completa ("opción C").

## Preguntas abiertas
- ¿Cuál es la frase corta (eslogan) del lodge?
