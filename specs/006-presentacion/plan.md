# Plan 006 – Presentación visual y página de inicio

- **Estado:** Aprobado (2026-12-07: el autor eligió la dirección visual "oscura y elegante" y autorizó los textos y la foto provisionales del inicio)
- **Spec:** [spec.md](spec.md)

## Enfoque
La lógica de negocio no cambia. Se agrega a la página de inicio un caso de uso que ya existe (`ObtenerCatalogoCabanas`) y nuevos componentes de presentación sin estado (sin `@client`). El resto es estilo: un **tema único** en `lib/core/theme.dart` que todas las páginas heredan.

## Cambios por capa

| Capa | Cambio |
|---|---|
| `domain` (home) | Sin cambios. `ContenidoHome` ya tiene frase, presentación, ubicación e imagen. |
| `domain` (core) | `esPendiente(String)` en `lib/core/domain/contenido.dart`: dice si un texto de `content/` sigue sin completar (`PENDIENTE` o vacío). Dart puro, con tests. |
| `presentation` (home) | `HeroSection` pasa a ser una portada a pantalla completa: foto de fondo (`img` con `object-fit: cover`, sin `lazy`), velo oscuro, `h1`, subtítulo (frase, o ubicación si la frase es `PENDIENTE`) y los botones "Reservar" (`/cabanas`) y "Conocer las cabañas" (`/#nuestras-cabanas`). Nuevos: `DatosRapidos` (ubicación, "N cabañas", "Desde N noches"), `PresentacionLodge` (texto + foto) y `NuestrasCabanas` (tarjetas). |
| `presentation` (home) | `HomePage` recibe también `ObtenerCatalogoCabanas`; si el catálogo falla, la página se construye sin las secciones que lo usan. |
| `presentation` (cabañas) | `CabanaCard` recibe el nivel del título (`h2` en `/cabanas`, `h3` en el inicio, para mantener el orden de encabezados) y pone `loading="lazy"` a la foto. Nuevo estilo de tarjeta: foto 4:3 arriba, superficie oscura, borde dorado fino. |
| `core` | `PiePagina` (`footer` con enlaces a Inicio y Cabañas y el año). Sin `nav`, para no duplicar la navegación principal. `Header` con el nuevo estilo y un enlace al inicio con el nombre del lodge. |
| `app` | `App` agrega `PiePagina`. `di.dart` no cambia (el caso de uso ya está registrado). `main.server.dart` deja de repetir los estilos globales. |
| Estilos | Paleta y tipografías en `theme.dart`; se ajustan los colores del calendario, del formulario y del panel para que tengan contraste AA sobre el fondo oscuro. |

## Paleta (contraste comprobado sobre el fondo `#0E1712`)

| Uso | Color | Contraste |
|---|---|---|
| Fondo | `#0E1712` | — |
| Superficie (tarjetas) | `#16241C` | — |
| Texto | `#EDE6D6` | ≈ 15:1 |
| Texto secundario | `#B9B19F` | ≈ 8:1 |
| Dorado (acentos, enlaces, botones) | `#C9A45C` | ≈ 7.7:1 |
| Error | `#FF8A80` | ≈ 8:1 |
| Texto sobre botón dorado | `#0E1712` | ≈ 7.7:1 |

## Contenido
- `content/home.json`: presentación y ubicación tomadas de la descripción de la Casa del Árbol (autorizado por el autor); foto de portada `casa-del-arbol-terraza.webp`; SEO del inicio. La frase sigue `PENDIENTE` (se muestra la ubicación en su lugar).

## Pruebas
- **TDD (Dart):** `esPendiente`, `HeroSection` (subtítulo con y sin frase, enlaces, imagen), `DatosRapidos`, `PresentacionLodge`, `NuestrasCabanas` y `CabanaCard` (nivel del título, `lazy`), `PiePagina`, `HomePage` (con el catálogo).
- **BDD:** `features/presentacion.feature` (incluye axe y celular de 375 px). Los escenarios de 001 a 005 no cambian.
- **Revisión visual:** capturas con `npm run capturas` antes de cerrar.

## Riesgos
- Las fuentes vienen de Google Fonts: si no cargan, se usan `Georgia` y la sans del sistema.
- La foto de portada es vertical (960×1280). En pantallas anchas se recorta con `object-fit: cover`; conviene una foto horizontal del lodge.
