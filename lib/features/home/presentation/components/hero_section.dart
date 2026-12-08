import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

import '../../../../core/domain/contenido.dart';
import '../../../../core/domain/imagen.dart';
import '../../../../core/theme.dart';
import '../../domain/entities/contenido_home.dart';

/// Portada a pantalla completa de la página de inicio (spec 006): fotos de
/// fondo con velo oscuro, nombre del lodge, subtítulo y dos llamados.
///
/// Con varias [fotos], se turnan con un fundido CSS (criterio 9) y una casilla
/// nativa "Pausar fotos" las detiene (WCAG 2.2.2). Con "reducir movimiento",
/// el tema global quita la animación y queda fija la primera (criterio 10).
/// Sin JavaScript ni `@client`.
class HeroSection extends StatelessComponent {
  const HeroSection({required this.contenido, this.fotos = const [], super.key});

  final ContenidoHome contenido;

  /// Fotos que se turnan (la primera de cada cabaña). Vacía: se usa la
  /// imagen principal de `content/home.json`.
  final List<Imagen> fotos;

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
      ]),
      div(classes: 'portada-contenido', [
        h1([.text(contenido.titulo)]),
        p(classes: 'portada-subtitulo', [.text(_subtitulo)]),
        div(classes: 'portada-acciones', [
          a(href: '/cabanas', classes: 'boton', [.text(contenido.textoBotonReserva)]),
          // Ruta completa: Jaspr agrega <base href="/">.
          a(href: '/#nuestras-cabanas', classes: 'boton-secundario', [.text('Conocer las cabañas')]),
        ]),
        if (rota) label(htmlFor: 'portada-pausa', classes: 'portada-pausa', [.text('Pausar fotos')]),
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
        display: .flex,
        position: .relative(),
        minHeight: 88.vh,
        overflow: .hidden,
        alignItems: .end,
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
        display: .inlineBlock,
        padding: .symmetric(vertical: 0.35.rem, horizontal: 0.9.rem),
        margin: .only(top: 1.5.rem),
        border: .all(width: 1.px, color: textoSuave),
        radius: .all(.circular(999.px)),
        color: texto,
        fontSize: 0.85.rem,
        cursor: .pointer,
        raw: {'background-color': 'rgba(14, 23, 18, 0.55)'},
      ),
      css('.portada-pausa-control:checked ~ .portada-contenido .portada-pausa').styles(
        border: .all(width: 1.px, color: dorado),
        color: dorado,
      ),
      css('.portada-pausa-control:focus-visible ~ .portada-contenido .portada-pausa').styles(
        outline: Outline(width: OutlineWidth(3.px), style: .solid, color: doradoClaro),
        raw: {'outline-offset': '3px'},
      ),
      // Velo oscuro: el texto crema siempre tiene contraste sobre la foto.
      css('&::after').styles(
        content: '',
        position: .absolute(top: .zero, right: .zero, bottom: .zero, left: .zero),
        raw: {
          'background':
              'linear-gradient(180deg, rgba(14,23,18,0.35) 0%, rgba(14,23,18,0.55) 45%, rgba(14,23,18,0.96) 100%)',
        },
      ),
      css('.portada-contenido').styles(
        position: .relative(),
        zIndex: ZIndex(1),
        width: 100.percent,
        maxWidth: anchoContenido,
        padding: .only(top: 6.rem, right: 1.5.rem, bottom: 4.rem, left: 1.5.rem),
        margin: .symmetric(horizontal: .auto),
      ),
      css('h1').styles(
        margin: .zero,
        color: texto,
        letterSpacing: 0.04.em,
        raw: {'font-size': 'clamp(3.25rem, 10vw, 7rem)'},
      ),
      css('.portada-subtitulo').styles(
        maxWidth: 36.rem,
        margin: .only(top: 0.5.rem, bottom: 2.rem),
        color: dorado,
        fontFamily: fuenteTitulos,
        fontStyle: .italic,
        raw: {'font-size': 'clamp(1.35rem, 3vw, 1.9rem)'},
      ),
      css('.portada-acciones').styles(display: .flex, flexWrap: .wrap, gap: .all(1.rem)),
    ]),
  ];
}
