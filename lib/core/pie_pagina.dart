import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

import 'theme.dart';

/// Pie de página de todas las páginas (spec 006).
///
/// Los enlaces van en una lista simple, no en un `nav`: la navegación
/// principal ya está en la cabecera y no debe repetirse como landmark.
class PiePagina extends StatelessComponent {
  const PiePagina({required this.anio, super.key});

  /// Año del aviso de copyright (lo pone el build).
  final int anio;

  @override
  Component build(BuildContext context) {
    return footer(classes: 'pie', [
      div(classes: 'pie-contenido', [
        p(classes: 'pie-marca', [
          img(src: logoRuta, alt: logoAlt, width: 40, height: 40, loading: MediaLoading.lazy, classes: 'pie-logo'),
          span([.text('Tree Tops')]),
        ]),
        ul(classes: 'pie-enlaces', [
          li([
            a(href: '/', [.text('Inicio')]),
          ]),
          li([
            a(href: '/cabanas', [.text('Cabañas')]),
          ]),
        ]),
        p(classes: 'pie-copyright', [.text('© $anio Tree Tops Lodge')]),
      ]),
    ]);
  }

  @css
  static List<StyleRule> get styles => [
    css('.pie', [
      css('&').styles(
        margin: .only(top: .auto),
        padding: .symmetric(vertical: 3.rem, horizontal: 1.5.rem),
        border: .only(
          top: .solid(color: borde, width: 1.px),
        ),
        backgroundColor: superficie,
      ),
      css('.pie-contenido').styles(
        display: .flex,
        maxWidth: anchoContenido,
        margin: .symmetric(horizontal: .auto),
        flexWrap: .wrap,
        alignItems: .center,
        justifyContent: .spaceBetween,
        gap: .all(1.5.rem),
      ),
      css('.pie-marca').styles(
        display: .flex,
        margin: .zero,
        alignItems: .center,
        gap: .all(0.75.rem),
        color: dorado,
        fontFamily: fuenteTitulos,
        fontSize: 1.75.rem,
        letterSpacing: 0.08.em,
      ),
      css('.pie-logo').styles(radius: .all(.circular(50.percent))),
      css('.pie-enlaces').styles(
        display: .flex,
        padding: .zero,
        margin: .zero,
        gap: .all(1.5.rem),
        listStyle: .none,
      ),
      css('.pie-enlaces a').styles(
        color: texto,
        textDecoration: TextDecoration(line: .none),
      ),
      css('.pie-enlaces a:hover').styles(
        color: doradoClaro,
        textDecoration: TextDecoration(line: .underline),
      ),
      css('.pie-copyright').styles(margin: .zero, color: textoSuave, fontSize: 0.875.rem),
    ]),
  ];
}
