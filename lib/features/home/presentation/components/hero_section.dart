import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

import '../../../../core/theme.dart';
import '../../domain/entities/contenido_home.dart';

/// Portada de la página de inicio: nombre, frase, foto principal y botón de reserva.
///
/// Recibe el contenido ya cargado; no tiene estado ni interactividad (sin `@client`).
class HeroSection extends StatelessComponent {
  const HeroSection({required this.contenido, super.key});

  final ContenidoHome contenido;

  @override
  Component build(BuildContext context) {
    return section(classes: 'hero', [
      h1([.text(contenido.titulo)]),
      p(classes: 'hero-frase', [.text(contenido.frase)]),
      img(src: contenido.imagenPrincipal.ruta, alt: contenido.imagenPrincipal.alt, classes: 'hero-imagen'),
      p([.text(contenido.presentacion)]),
      a(href: '/cabanas', classes: 'hero-boton', [.text(contenido.textoBotonReserva)]),
    ]);
  }

  @css
  static List<StyleRule> get styles => [
    css('.hero', [
      css('&').styles(
        display: .flex,
        maxWidth: 60.rem,
        padding: .all(2.rem),
        margin: .symmetric(horizontal: .auto),
        flexDirection: .column,
        alignItems: .center,
        gap: .all(1.rem),
        textAlign: .center,
      ),
      css('.hero-frase').styles(fontSize: 1.5.rem),
      css('.hero-imagen').styles(width: 100.percent, height: .auto, radius: .all(.circular(8.px))),
      css('.hero-boton', [
        css('&').styles(
          padding: .symmetric(vertical: 0.75.rem, horizontal: 2.rem),
          radius: .all(.circular(8.px)),
          color: Colors.white,
          fontWeight: .w700,
          textDecoration: TextDecoration(line: .none),
          backgroundColor: primaryColor,
        ),
        css('&:focus-visible').styles(
          outline: Outline(width: OutlineWidth(3.px), style: .solid, color: Colors.black),
        ),
      ]),
    ]),
  ];
}
