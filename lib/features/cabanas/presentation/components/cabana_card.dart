import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

import '../../domain/entities/cabana.dart';
import '../formatos.dart';
import '../../../../core/theme.dart';

/// Tarjeta de una cabaña en el catálogo. El único enlace es el nombre (h2),
/// así cada tarjeta tiene un enlace con un nombre accesible claro.
class CabanaCard extends StatelessComponent {
  const CabanaCard({required this.cabana, this.nivelTitulo = 2, super.key});

  final Cabana cabana;

  /// `2` en el catálogo (debajo del h1) y `3` dentro de una sección con h2,
  /// para que los encabezados sigan en orden.
  final int nivelTitulo;

  @override
  Component build(BuildContext context) {
    final foto = cabana.fotos.first;
    final enlace = [
      a(href: '/cabanas/${cabana.id}', [.text(cabana.nombre)]),
    ];
    return article(classes: 'cabana-card', [
      img(src: foto.ruta, alt: foto.alt, classes: 'cabana-card-foto', loading: MediaLoading.lazy),
      if (nivelTitulo == 3) h3(enlace) else h2(enlace),
      if (cabana.ubicacion case final ubicacion?)
        p(classes: 'cabana-card-ubicacion', [.text(textoUbicacionCorta(ubicacion))]),
      p([.text(textoCapacidad(cabana.capacidad))]),
      p(classes: 'cabana-precio', [.text(textoPrecio(cabana.precio))]),
    ]);
  }

  @css
  static List<StyleRule> get styles => [
    css('.cabana-card', [
      css('&').styles(
        display: .flex,
        overflow: .hidden,
        padding: .only(bottom: 1.25.rem),
        border: .all(width: 1.px, color: borde),
        radius: .all(.circular(18.px)),
        flexDirection: .column,
        gap: .all(0.35.rem),
        backgroundColor: superficie,
        raw: {'box-shadow': '0 18px 40px rgba(0, 0, 0, 0.35)', 'transition': 'border-color 0.2s, transform 0.2s'},
      ),
      css('&:hover').styles(
        border: .all(width: 1.px, color: dorado),
        raw: {'transform': 'translateY(-3px)'},
      ),
      css('.cabana-card-foto').styles(
        width: 100.percent,
        margin: .only(bottom: 0.75.rem),
        raw: {'aspect-ratio': '4 / 3', 'object-fit': 'cover'},
      ),
      // Jaspr solo antepone `.cabana-card` al primer selector de una lista con
      // comas: por eso cada selector va por separado.
      for (final titulo in ['h2', 'h3']) ...[
        css(titulo).styles(
          margin: .symmetric(vertical: .zero, horizontal: 1.25.rem),
          fontSize: 1.75.rem,
        ),
        css('$titulo a', [
          css('&').styles(
            color: texto,
            textDecoration: TextDecoration(line: .none),
          ),
          css('&:hover').styles(color: doradoClaro),
        ]),
      ],
      css('p').styles(
        margin: .symmetric(vertical: .zero, horizontal: 1.25.rem),
        color: textoSuave,
      ),
    ]),
    css('.cabana-precio').styles(color: dorado, fontWeight: .w600),
  ];
}
