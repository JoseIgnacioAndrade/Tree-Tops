# Spec 006 – Presentación visual y página de inicio atractiva

- **Estado:** Borrador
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
Identidad visual **"bosque"**, inspirada en las fotos del lodge:

| Elemento | Propuesta |
|---|---|
| Colores | Verde bosque profundo (fondos y títulos), verde hoja (detalles), crema cálido (fondo general en vez de blanco), naranja terracota como acento de los botones (como la hamaca de la Casa del Árbol). Todo con contraste AA. |
| Tipografía | Títulos con una serif elegante (**Fraunces**) y texto con una sans legible (**Inter**). |
| Encabezado | Logo y menú sobre la foto de portada (transparente), y fondo verde al bajar a las otras páginas. Menú usable con teclado y en celular. |
| Formas | Esquinas redondeadas, sombras suaves en tarjetas, fotos grandes. Animaciones mínimas y desactivadas si el usuario pide "reducir movimiento". |

**Página de inicio, de arriba abajo:**
1. **Portada a pantalla completa:** foto principal de fondo con un velo oscuro, `h1` "Tree Tops", la frase del lodge y dos botones: "Ver cabañas" y "Consultar disponibilidad".
2. **Franja de datos rápidos:** ubicación (p. ej. "A 35 minutos de Quito"), número de cabañas y estadía mínima. Se calculan del contenido; no se escriben a mano.
3. **Presentación del lodge:** texto de presentación junto a una foto.
4. **Nuestras cabañas:** una tarjeta por cabaña con foto grande, nombre (enlace a su página), capacidad y precio por 5 noches.
5. **Llamado final:** "¿Listo para dormir entre árboles?" con botón a las cabañas.
6. **Pie de página:** nombre del lodge, enlaces a Inicio y Cabañas, y el año.

Las demás páginas **no cambian su funcionamiento**: solo heredan colores, tipografía, encabezado y pie. El catálogo y el detalle reciben tarjetas y fotos con el nuevo estilo.

## Criterios de aceptación
<!-- Cada uno se convierte en un Escenario en features/presentacion.feature -->
1. **Dado** que abro `/`, **entonces** veo un único `h1` "Tree Tops", la frase del lodge y los enlaces "Ver cabañas" (a `/cabanas`) y "Consultar disponibilidad".
2. **Dado** que abro `/`, **entonces** veo la sección "Nuestras cabañas" con una tarjeta por cada cabaña de `content/cabanas.json`, cada una con su foto (con `alt`), su nombre como enlace a `/cabanas/{id}`, su capacidad y su precio.
3. **Dado** que abro `/`, **entonces** veo la ubicación del lodge, la cantidad de cabañas ("3 cabañas") y la estadía mínima ("Desde 5 noches").
4. **Dado** que abro cualquier página, **entonces** veo el pie de página con enlaces a Inicio y Cabañas.
5. **Dado** que abro `/` en un celular (375 px de ancho), **entonces** no hay desplazamiento horizontal y el menú se puede usar.
6. **Dado** que navego con el teclado, **entonces** todos los enlaces y botones muestran el foco y siguen un orden lógico.
7. **Dado** que abro `/`, `/cabanas` o `/cabanas/casa-del-arbol`, **entonces** la revisión automática de accesibilidad (axe) no encuentra problemas de contraste ni de estructura.
8. **Dado** que un texto de `content/` sigue como `PENDIENTE`, **entonces** esa parte no se muestra en la página (en vez de mostrar la palabra "PENDIENTE"). La regla de "sin `PENDIENTE` antes de publicar" sigue vigente.
9. Los escenarios BDD de las specs 001 a 005 siguen pasando sin cambios en su comportamiento.

## Contenido necesario (lo aporta la familia)
- [x] Casa del Árbol: descripción y una foto (entregadas el 2026-12-07)
- [ ] Casa de Piedra y Cabaña Ilaló: descripción y fotos
- [ ] Comodidades de cada cabaña
- [ ] Inicio: frase corta (eslogan), texto de presentación del lodge, ubicación y **foto principal** horizontal
- [ ] Opcional: logo definitivo

## SEO
- Título de la página de inicio: viene de `content/home.json` (≤ 60 caracteres).
- Meta description (≤ 155 caracteres): viene de `content/home.json`.
- Las fotos van en `.webp`, con `width`/`height` para evitar saltos de diseño, y las que no están en la portada con `loading="lazy"`.

## Fuera de alcance
- Versión en inglés.
- Galería con carrusel o pantalla completa (se puede agregar cuando haya varias fotos por cabaña).
- Mapa interactivo y datos de contacto (no hay datos todavía).
- Cambios en la lógica de disponibilidad, reserva o panel.

## Preguntas abiertas
- ¿Se puede usar para el inicio la primera parte de la descripción de la Casa del Árbol ("Estamos ubicados a tan solo 35 minutos de Quito. Ofrecemos privacidad y relajación…") como presentación del lodge y "A 35 minutos de Quito" como ubicación?
- ¿Cuál es la frase corta (eslogan) del lodge?
- Mientras llega la foto principal del lodge, ¿se usa la de la Casa del Árbol en la portada?
