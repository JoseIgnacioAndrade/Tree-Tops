import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

import '../../domain/entities/cabana.dart';
import '../formatos.dart';

/// Tarjeta de una cabaña en el catálogo. El único enlace es el nombre (h2),
/// así cada tarjeta tiene un enlace con un nombre accesible claro.
class CabanaCard extends StatelessComponent {
  const CabanaCard({required this.cabana, super.key});

  final Cabana cabana;

  @override
  Component build(BuildContext context) {
    final foto = cabana.fotos.first;
    return article(classes: 'cabana-card', [
      img(src: foto.ruta, alt: foto.alt, classes: 'cabana-card-foto'),
      h2([
        a(href: '/cabanas/${cabana.id}', [.text(cabana.nombre)]),
      ]),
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
