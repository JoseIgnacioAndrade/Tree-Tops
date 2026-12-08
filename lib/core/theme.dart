import 'package:jaspr/dom.dart';

// Tema visual del sitio (spec 006): oscuro y elegante, "lodge de bosque".
// Contrastes comprobados sobre [fondo] en specs/006-presentacion/plan.md.

/// Fondo general: verde casi negro.
const fondo = Color('#0E1712');

/// Superficie de tarjetas, pie y diálogos.
const superficie = Color('#16241C');

/// Superficie un poco más clara (botones secundarios, campos).
const superficieAlta = Color('#1E3026');

/// Bordes finos y separadores.
const borde = Color('#3A4A40');

/// Texto principal (crema).
const texto = Color('#EDE6D6');

/// Texto secundario.
const textoSuave = Color('#B9B19F');

/// Acento dorado: enlaces, botones y detalles.
const dorado = Color('#C9A45C');

/// Dorado al pasar el mouse.
const doradoClaro = Color('#E0C285');

/// Mensajes de error (contraste AA sobre [fondo] y [superficie]).
const colorError = Color('#FF8A80');

/// Ancho máximo del contenido.
const anchoContenido = Unit.rem(72);

const fuenteTitulos = FontFamily.list([FontFamily('Cormorant Garamond'), FontFamily('Georgia'), FontFamilies.serif]);
const fuenteTexto = FontFamily.list([FontFamily('Inter'), FontFamily('Segoe UI'), FontFamilies.sansSerif]);

/// Estilos globales. Es la única fuente de estilos generales del sitio.
@css
List<StyleRule> get styles => [
  css.import(
    'https://fonts.googleapis.com/css2?family=Cormorant+Garamond:wght@500;600;700&family=Inter:wght@400;500;600&display=swap',
  ),
  css('*, *::before, *::after').styles(boxSizing: .borderBox),
  css('html, body').styles(
    width: 100.percent,
    minHeight: 100.vh,
    padding: .zero,
    margin: .zero,
    color: texto,
    fontFamily: fuenteTexto,
    lineHeight: 1.6.em,
    backgroundColor: fondo,
  ),
  css('h1, h2, h3').styles(
    margin: .only(top: .zero, bottom: 0.5.em),
    color: texto,
    fontFamily: fuenteTitulos,
    fontWeight: .w600,
    lineHeight: 1.15.em,
    letterSpacing: 0.01.em,
  ),
  css('h1').styles(raw: {'font-size': 'clamp(2.5rem, 6vw, 4.5rem)'}),
  css('h2').styles(raw: {'font-size': 'clamp(1.9rem, 4vw, 2.75rem)'}),
  css('h3').styles(fontSize: 1.6.rem),
  // Títulos de las páginas internas: una línea dorada corta debajo (spec 009).
  css('main:not(.inicio) h1::after').styles(
    display: .block,
    width: 3.5.rem,
    height: 2.px,
    margin: .only(top: 0.9.rem),
    backgroundColor: dorado,
    raw: {'content': '""'},
  ),
  css('a').styles(color: dorado),
  css('a:hover').styles(color: doradoClaro),
  css('img').styles(maxWidth: 100.percent),
  css(':focus-visible').styles(
    outline: Outline(width: OutlineWidth(3.px), style: .solid, color: doradoClaro),
    raw: {'outline-offset': '3px'},
  ),
  // Texto solo para lectores de pantalla (por ejemplo, "se abre en una pestaña nueva").
  css('.solo-lectores').styles(
    position: .absolute(),
    width: 1.px,
    height: 1.px,
    overflow: .hidden,
    raw: {'clip': 'rect(0 0 0 0)', 'white-space': 'nowrap'},
  ),
  // Contenido de las páginas internas (el inicio ocupa todo el ancho).
  css('main:not(.inicio)').styles(
    width: 100.percent,
    maxWidth: anchoContenido,
    padding: .symmetric(vertical: 2.5.rem, horizontal: 1.5.rem),
    margin: .symmetric(horizontal: .auto),
  ),
  // Botones de enlace.
  css('.boton, .boton-secundario', [
    css('&').styles(
      display: .inlineFlex,
      padding: .symmetric(vertical: 0.85.rem, horizontal: 1.75.rem),
      radius: .all(.circular(999.px)),
      alignItems: .center,
      fontWeight: .w600,
      textDecoration: TextDecoration(line: .none),
      letterSpacing: 0.02.em,
      raw: {'transition': 'background-color 0.2s, color 0.2s, border-color 0.2s'},
    ),
  ]),
  css('.boton', [
    css('&').styles(
      border: .all(width: 1.px, color: dorado),
      color: fondo,
      backgroundColor: dorado,
    ),
    css('&:hover').styles(color: fondo, backgroundColor: doradoClaro),
  ]),
  css('.boton-secundario', [
    css('&').styles(
      border: .all(width: 1.px, color: texto),
      color: texto,
      raw: {'background-color': 'rgba(14, 23, 18, 0.35)'},
    ),
    css('&:hover').styles(
      border: .all(width: 1.px, color: doradoClaro),
      color: doradoClaro,
    ),
  ]),
  // Botones y campos de formularios (calendario, reserva, panel).
  css('button').styles(
    padding: .symmetric(vertical: 0.6.rem, horizontal: 1.25.rem),
    border: .all(width: 1.px, color: borde),
    radius: .all(.circular(999.px)),
    color: texto,
    fontFamily: fuenteTexto,
    fontSize: 1.rem,
    fontWeight: .w500,
    backgroundColor: superficieAlta,
    cursor: .pointer,
  ),
  // El botón que envía un formulario es el principal: dorado (spec 009).
  css('form button[type="submit"]').styles(
    padding: .symmetric(vertical: 0.85.rem, horizontal: 1.9.rem),
    border: .all(width: 1.px, color: dorado),
    color: fondo,
    fontWeight: .w600,
    backgroundColor: dorado,
  ),
  css('form button[type="submit"]:hover:not(:disabled)').styles(backgroundColor: doradoClaro),
  css('form button[type="submit"]:disabled').styles(raw: {'opacity': '0.65'}),
  css('button:hover:not(:disabled)').styles(
    border: .all(width: 1.px, color: dorado),
  ),
  css('button:disabled').styles(cursor: .notAllowed),
  css('input, textarea, select').styles(
    color: texto,
    fontFamily: fuenteTexto,
    fontSize: 1.rem,
    backgroundColor: const Color('#0B130F'),
    raw: {'transition': 'border-color 0.2s'},
  ),
  css('input:focus').styles(
    border: .all(width: 1.px, color: dorado),
  ),
  css('textarea:focus').styles(
    border: .all(width: 1.px, color: dorado),
  ),
  css.media(MediaQuery.raw('(prefers-reduced-motion: reduce)'), [
    css('*, *::before, *::after').styles(
      raw: {'transition': 'none !important', 'animation': 'none !important', 'scroll-behavior': 'auto !important'},
    ),
  ]),
];

/// Logo del lodge (circular, borde transparente). Se genera con
/// `node scripts/logo.mjs <imagen>` (spec 006, criterio 11).
const logoRuta = '/images/logo-tree-tops.webp';
const logoAlt = 'Logo de Tree Tops Lodge';
