import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

import '../../../../core/domain/contenido.dart';
import '../../../../core/theme.dart';
import '../../domain/entities/contenido_home.dart';

/// Portada a pantalla completa de la página de inicio (spec 006): foto de
/// fondo con velo oscuro, nombre del lodge, subtítulo y dos llamados.
///
/// Sin estado ni interactividad (sin `@client`).
class HeroSection extends StatelessComponent {
  const HeroSection({required this.contenido, super.key});

  final ContenidoHome contenido;

  /// La frase del lodge; mientras siga pendiente, la ubicación.
  String get _subtitulo => esPendiente(contenido.frase) ? contenido.ubicacion : contenido.frase;

  @override
  Component build(BuildContext context) {
    return section(classes: 'portada', [
      // Es la foto principal: se carga de inmediato (sin lazy).
      img(src: contenido.imagenPrincipal.ruta, alt: contenido.imagenPrincipal.alt, classes: 'portada-foto'),
      div(classes: 'portada-contenido', [
        h1([.text(contenido.titulo)]),
        p(classes: 'portada-subtitulo', [.text(_subtitulo)]),
        div(classes: 'portada-acciones', [
          a(href: '/cabanas', classes: 'boton', [.text(contenido.textoBotonReserva)]),
          // Ruta completa: Jaspr agrega <base href="/">.
          a(href: '/#nuestras-cabanas', classes: 'boton-secundario', [.text('Conocer las cabañas')]),
        ]),
      ]),
    ]);
  }

  @css
  static List<StyleRule> get styles => [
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
        raw: {'object-fit': 'cover', 'object-position': 'center 30%'},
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
