import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

import '../../../../core/domain/contenido.dart';
import '../../../../core/domain/imagen.dart';
import '../../../../core/theme.dart';
import '../../domain/entities/contenido_home.dart';

/// Portada de la página de inicio (spec 006): a la izquierda el logo, el
/// subtítulo, los datos y dos llamados; a la derecha las fotos en un marco con
/// forma de arco (criterio 12). En el celular, las fotos van arriba.
///
/// Con varias [fotos], se turnan con un fundido CSS (criterio 9) y una casilla
/// nativa "Pausar fotos" las detiene (WCAG 2.2.2). Con "reducir movimiento",
/// el tema global quita la animación y queda fija la primera (criterio 10).
/// Sin JavaScript ni `@client`.
class HeroSection extends StatelessComponent {
  const HeroSection({required this.contenido, this.fotos = const [], this.datos = const [], super.key});

  final ContenidoHome contenido;

  /// Fotos que se turnan (la primera de cada cabaña). Vacía: se usa la
  /// imagen principal de `content/home.json`.
  final List<Imagen> fotos;

  /// Datos del lodge en una línea bajo el título ("3 cabañas · Desde 5 noches").
  final List<String> datos;

  /// Segundos que se ve cada foto y duración del fundido.
  static const segundosPorFoto = 6;
  static const segundosFundido = 1.5;

  /// Hay una animación (`@keyframes`) por cantidad de fotos, hasta este máximo.
  static const maxFotos = 6;

  List<Imagen> get _fotos => fotos.isEmpty ? [contenido.imagenPrincipal] : fotos.take(maxFotos).toList();

  /// La frase del lodge; mientras siga pendiente, la ubicación.
  String get _subtitulo => esPendiente(contenido.frase) ? contenido.ubicacion : contenido.frase;

  @override
  Component build(BuildContext context) {
    final lista = _fotos;
    final rota = lista.length > 1;
    return section(classes: 'portada', [
      // La casilla va antes que las fotos para que el CSS (`:checked ~`) las pause.
      if (rota) input(type: InputType.checkbox, id: 'portada-pausa', classes: 'portada-pausa-control'),
      div(classes: 'portada-fotos', [
        for (final (i, foto) in lista.indexed)
          img(
            src: foto.ruta,
            alt: foto.alt,
            classes: 'portada-foto',
            // La primera se ve al cargar; las demás pueden esperar.
            loading: i == 0 ? null : MediaLoading.lazy,
            styles: rota ? _animacion(i, lista.length) : null,
          ),
        // Botón redondo en la esquina: ⏸ mientras rotan, ▶ en pausa (dibujados con CSS).
        if (rota)
          label(
            htmlFor: 'portada-pausa',
            classes: 'portada-pausa',
            attributes: {'title': 'Pausar fotos'},
            [
              span(classes: 'icono-pausa', attributes: {'aria-hidden': 'true'}, []),
              span(classes: 'icono-reanudar', attributes: {'aria-hidden': 'true'}, []),
              span(classes: 'solo-lectores', [.text('Pausar fotos')]),
            ],
          ),
      ]),
      div(classes: 'portada-contenido', [
        // El logo ya dice "Tree Tops": el nombre queda como texto solo para
        // lectores de pantalla y buscadores (alt vacío para no repetirlo).
        h1([
          img(src: logoRuta, alt: '', width: 192, height: 192, classes: 'portada-logo'),
          span(classes: 'solo-lectores', [.text(contenido.titulo)]),
        ]),
        p(classes: 'portada-subtitulo', [.text(_subtitulo)]),
        if (datos.isNotEmpty)
          ul(classes: 'portada-datos', [
            for (final dato in datos) li([.text(dato)]),
          ]),
        div(classes: 'portada-acciones', [
          a(href: '/cabanas', classes: 'boton', [.text(contenido.textoBotonReserva)]),
          // Ruta completa: Jaspr agrega <base href="/">.
          a(href: '/#nuestras-cabanas', classes: 'boton-secundario', [.text('Conocer las cabañas')]),
        ]),
      ]),
    ]);
  }

  /// Nombre, duración y retraso de la animación de la foto [i] de [total]. El
  /// retraso negativo de la primera hace que se vea completa desde el inicio.
  static Styles _animacion(int i, int total) => Styles(
    raw: {
      'animation-name': 'portada-fundido-$total',
      'animation-duration': '${total * segundosPorFoto}s',
      'animation-delay': '${i * segundosPorFoto - segundosFundido}s',
    },
  );

  /// `@keyframes portada-fundido-N`: aparece, se queda [segundosPorFoto] y se va.
  static List<StyleRule> get _fundidos => [
    for (var n = 2; n <= maxFotos; n++)
      css.keyframes('portada-fundido-$n', {
        '0%': Styles(raw: {'opacity': '0'}),
        _pct(segundosFundido, n): Styles(raw: {'opacity': '1'}),
        _pct(segundosPorFoto.toDouble(), n): Styles(raw: {'opacity': '1'}),
        _pct(segundosPorFoto + segundosFundido, n): Styles(raw: {'opacity': '0'}),
        '100%': Styles(raw: {'opacity': '0'}),
      }),
  ];

  static String _pct(double segundos, int total) =>
      '${(segundos / (total * segundosPorFoto) * 100).toStringAsFixed(2)}%';

  @css
  static List<StyleRule> get styles => [
    ..._fundidos,
    css('.portada', [
      css('&').styles(
        display: .grid,
        position: .relative(),
        maxWidth: anchoContenido,
        padding: .only(top: 3.5.rem, right: 1.5.rem, bottom: 4.5.rem, left: 1.5.rem),
        margin: .symmetric(horizontal: .auto),
        alignItems: .center,
        gap: Gap(row: 2.5.rem, column: 4.rem),
        raw: {'grid-template-columns': 'minmax(0, 1.05fr) minmax(0, 1fr)'},
      ),
      // Marco en arco con un filete dorado: las fotos se ven completas y nítidas.
      css('.portada-fotos').styles(
        position: .relative(),
        overflow: .hidden,
        raw: {
          'grid-column': '2',
          'grid-row': '1',
          'aspect-ratio': '4 / 5',
          'border-radius': '999px 999px 18px 18px',
          'outline': '1px solid rgba(201, 164, 92, 0.55)',
          'outline-offset': '12px',
          'box-shadow': '0 30px 60px rgba(0, 0, 0, 0.5)',
        },
      ),
      css('.portada-foto').styles(
        position: .absolute(top: .zero, left: .zero),
        width: 100.percent,
        height: 100.percent,
        raw: {
          'object-fit': 'cover',
          'object-position': 'center 30%',
          'animation-timing-function': 'ease-in-out',
          'animation-iteration-count': 'infinite',
          'animation-fill-mode': 'both',
        },
      ),
      // Solo se ve la primera hasta que empieza la animación (o si no la hay).
      css('.portada-foto + .portada-foto').styles(raw: {'opacity': '0'}),
      css('.portada-pausa-control:checked ~ .portada-fotos .portada-foto').styles(
        raw: {'animation-play-state': 'paused'},
      ),
      // Casilla visualmente oculta: se usa con su etiqueta "Pausar fotos".
      css('.portada-pausa-control').styles(
        position: .absolute(),
        width: 1.px,
        height: 1.px,
        overflow: .hidden,
        raw: {'clip': 'rect(0 0 0 0)', 'white-space': 'nowrap'},
      ),
      css('.portada-pausa').styles(
        display: .flex,
        position: .absolute(right: 1.5.rem, bottom: 1.5.rem),
        zIndex: ZIndex(2),
        width: 2.75.rem,
        height: 2.75.rem,
        border: .all(width: 1.px, color: textoSuave),
        radius: .all(.circular(50.percent)),
        cursor: .pointer,
        justifyContent: .center,
        alignItems: .center,
        color: texto,
        raw: {'background-color': 'rgba(14, 23, 18, 0.6)'},
      ),
      css('.portada-pausa:hover').styles(
        border: .all(width: 1.px, color: dorado),
        color: dorado,
      ),
      // Dos barras (pausa) y un triángulo (reanudar), con el color del texto.
      css('.icono-pausa').styles(
        width: 0.8.rem,
        height: 0.9.rem,
        raw: {'border-left': '0.27rem solid currentColor', 'border-right': '0.27rem solid currentColor'},
      ),
      css('.icono-reanudar').styles(
        display: .none,
        width: .zero,
        height: .zero,
        margin: .only(left: 0.2.rem),
        raw: {
          'border-top': '0.5rem solid transparent',
          'border-bottom': '0.5rem solid transparent',
          'border-left': '0.8rem solid currentColor',
        },
      ),
      css('.portada-pausa-control:checked ~ .portada-fotos .portada-pausa').styles(
        border: .all(width: 1.px, color: dorado),
        color: dorado,
      ),
      css('.portada-pausa-control:checked ~ .portada-fotos .icono-pausa').styles(display: .none),
      css('.portada-pausa-control:checked ~ .portada-fotos .icono-reanudar').styles(display: .block),
      css('.portada-pausa-control:focus-visible ~ .portada-fotos .portada-pausa').styles(
        outline: Outline(width: OutlineWidth(3.px), style: .solid, color: doradoClaro),
        raw: {'outline-offset': '3px'},
      ),
      css('.portada-contenido').styles(raw: {'grid-column': '1', 'grid-row': '1'}),
      css('h1').styles(margin: .zero, lineHeight: .zero),
      css('.portada-logo').styles(
        width: 12.rem,
        height: .auto,
        radius: .all(.circular(50.percent)),
        raw: {
          'width': 'clamp(8rem, 16vw, 12rem)',
          'box-shadow': '0 0 0 3px rgba(201, 164, 92, 0.6), 0 18px 40px rgba(0, 0, 0, 0.45)',
        },
      ),
      css('.portada-subtitulo').styles(
        maxWidth: 36.rem,
        margin: .only(top: 1.25.rem, bottom: 0.75.rem),
        color: dorado,
        fontFamily: fuenteTitulos,
        fontStyle: .italic,
        raw: {'font-size': 'clamp(1.35rem, 3vw, 1.9rem)'},
      ),
      css('.portada-datos').styles(
        display: .flex,
        padding: .zero,
        margin: .only(top: .zero, bottom: 2.rem),
        flexWrap: .wrap,
        gap: Gap(row: 0.25.rem, column: 0.75.rem),
        listStyle: .none,
        color: texto,
        fontSize: 0.85.rem,
        fontWeight: .w500,
        textTransform: .upperCase,
        letterSpacing: 0.14.em,
      ),
      // Separador "·" entre datos (decorativo: no lo leen los lectores de pantalla).
      css('.portada-datos li + li::before').styles(
        margin: .only(right: 0.75.rem),
        color: dorado,
        raw: {'content': '"·"'},
      ),
      css('.portada-acciones').styles(display: .flex, flexWrap: .wrap, gap: .all(1.rem)),
    ]),
    // Celular: una columna, primero las fotos (más anchas que altas) y luego el texto.
    css.media(MediaQuery.raw('(max-width: 760px)'), [
      css('.portada').styles(
        padding: .only(top: 2.rem, right: 1.5.rem, bottom: 3.rem, left: 1.5.rem),
        raw: {'grid-template-columns': 'minmax(0, 1fr)'},
      ),
      css('.portada .portada-fotos').styles(raw: {'grid-column': '1', 'grid-row': '1', 'aspect-ratio': '4 / 3'}),
      css('.portada .portada-contenido').styles(raw: {'grid-column': '1', 'grid-row': '2'}),
    ]),
  ];
}
