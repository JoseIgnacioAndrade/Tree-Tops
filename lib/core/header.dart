import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';
import 'package:jaspr_router/jaspr_router.dart';

import 'theme.dart';

/// Cabecera fija de todas las páginas: logo y nombre del lodge (enlace al
/// inicio) y navegación principal (spec 006, criterio 11).
class Header extends StatelessComponent {
  const Header({super.key});

  @override
  Component build(BuildContext context) {
    var activePath = context.url;

    return header(classes: 'cabecera', [
      div(classes: 'cabecera-contenido', [
        a(href: '/', classes: 'cabecera-marca', [
          // Ancho y alto fijos: la cabecera no salta mientras carga el logo.
          img(src: logoRuta, alt: logoAlt, width: 48, height: 48, classes: 'cabecera-logo'),
          span([.text('Tree Tops')]),
        ]),
        nav(
          attributes: {'aria-label': 'Principal'},
          [
            for (var route in [
              (label: 'Inicio', path: '/'),
              (label: 'Cabañas', path: '/cabanas'),
            ])
              div(classes: activePath == route.path ? 'active' : null, [
                Link(to: route.path, child: .text(route.label)),
              ]),
          ],
        ),
      ]),
    ]);
  }

  @css
  static List<StyleRule> get styles => [
    css('.cabecera', [
      css('&').styles(
        position: .sticky(top: .zero),
        zIndex: ZIndex(10),
        border: .only(
          bottom: .solid(color: borde, width: 1.px),
        ),
        raw: {'background-color': 'rgba(14, 23, 18, 0.92)', 'backdrop-filter': 'blur(8px)'},
      ),
      css('.cabecera-contenido').styles(
        display: .flex,
        maxWidth: anchoContenido,
        padding: .symmetric(vertical: 0.75.rem, horizontal: 1.5.rem),
        margin: .symmetric(horizontal: .auto),
        flexWrap: .wrap,
        alignItems: .center,
        justifyContent: .spaceBetween,
        gap: .all(1.rem),
      ),
      css('.cabecera-marca').styles(
        display: .flex,
        alignItems: .center,
        gap: .all(0.75.rem),
        color: dorado,
        fontFamily: fuenteTitulos,
        fontSize: 1.75.rem,
        fontWeight: .w600,
        textDecoration: TextDecoration(line: .none),
        letterSpacing: 0.08.em,
      ),
      css('.cabecera-logo').styles(
        radius: .all(.circular(50.percent)),
        raw: {'box-shadow': '0 0 0 2px rgba(201, 164, 92, 0.55)'},
      ),
      css('nav').styles(display: .flex, gap: .all(0.5.rem)),
      css('nav a', [
        css('&').styles(
          display: .block,
          padding: .symmetric(vertical: 0.5.rem, horizontal: 0.9.rem),
          radius: .all(.circular(999.px)),
          color: texto,
          fontWeight: .w500,
          textDecoration: TextDecoration(line: .none),
        ),
        css('&:hover').styles(color: doradoClaro),
      ]),
      css('nav div.active a').styles(
        border: .all(width: 1.px, color: dorado),
        color: dorado,
      ),
    ]),
  ];
}
