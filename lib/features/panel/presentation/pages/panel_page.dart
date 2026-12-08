import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

import '../components/panel_familia.dart';

/// Página `/panel` (spec 005). Privada: `noindex, nofollow` y fuera del menú.
/// La protección real son las reglas de Firestore, no esta página.
class PanelPage extends StatelessComponent {
  const PanelPage({required this.cabanasJson, super.key});

  /// Resumen del catálogo, para mostrar el nombre de cada cabaña.
  final String cabanasJson;

  @override
  Component build(BuildContext context) {
    return main_(classes: 'pagina', [
      Document.head(
        title: 'Panel – Tree Tops Lodge',
        meta: {
          'description': 'Panel privado de la familia de Tree Tops.',
          'robots': 'noindex, nofollow',
        },
      ),
      h1([.text('Panel de la familia')]),
      PanelFamilia(cabanasJson: cabanasJson),
    ]);
  }
}
