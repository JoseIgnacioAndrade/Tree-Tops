import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

import '../../domain/entities/catalogo_cabanas.dart';
import '../components/cabana_card.dart';

/// Página `/cabanas`: las cabañas del lodge para compararlas.
class CabanasPage extends StatelessComponent {
  const CabanasPage({required this.catalogo, super.key});

  final CatalogoCabanas catalogo;

  @override
  Component build(BuildContext context) {
    return main_(classes: 'pagina', [
      Document.head(title: catalogo.seo.titulo, meta: {'description': catalogo.seo.descripcion}),
      h1([.text('Cabañas')]),
      div(classes: 'cabanas-lista', [
        for (final cabana in catalogo.cabanas) CabanaCard(cabana: cabana),
      ]),
    ]);
  }

  @css
  static List<StyleRule> get styles => [
    css('.pagina').styles(
      width: 100.percent,
      maxWidth: 70.rem,
      padding: .all(2.rem),
      margin: .symmetric(horizontal: .auto),
      boxSizing: .borderBox,
    ),
    css('.cabanas-lista').styles(
      display: .grid,
      gap: .all(1.75.rem),
      raw: {'grid-template-columns': 'repeat(auto-fit, minmax(min(100%, 18rem), 1fr))'},
    ),
  ];
}
