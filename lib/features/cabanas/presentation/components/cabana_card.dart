import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

import '../../domain/entities/cabana.dart';
import '../formatos.dart';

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
    final enlace = [a(href: '/cabanas/${cabana.id}', [.text(cabana.nombre)])];
    return article(classes: 'cabana-card', [
      img(src: foto.ruta, alt: foto.alt, classes: 'cabana-card-foto', loading: MediaLoading.lazy),
      if (nivelTitulo == 3) h3(enlace) else h2(enlace),
      p([.text(textoCapacidad(cabana.capacidad))]),
      p(classes: 'cabana-precio', [.text(textoPrecio(cabana.precio))]),
    ]);
  }

  @css
  static List<StyleRule> get styles => [
    css('.cabana-card', [
      css('&').styles(
        display: .flex,
        padding: .all(1.rem),
        border: .all(width: 1.px, color: const Color('#d0d0d0')),
        radius: .all(.circular(8.px)),
        flexDirection: .column,
        gap: .all(0.5.rem),
      ),
      css('.cabana-card-foto').styles(width: 100.percent, height: .auto, radius: .all(.circular(6.px))),
      css('h2').styles(margin: .zero),
    ]),
    css('.cabana-precio').styles(fontWeight: .w700),
  ];
}
