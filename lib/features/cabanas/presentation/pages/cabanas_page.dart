import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

/// Página `/cabanas` provisional para que el botón "Reservar" de la spec 001
/// tenga destino. La reemplaza el catálogo real de la spec 002.
class CabanasPage extends StatelessComponent {
  const CabanasPage({super.key});

  @override
  Component build(BuildContext context) {
    return main_([
      Document.head(title: 'Cabañas – Tree Tops Lodge', meta: {'description': 'Cabañas del lodge Tree Tops.'}),
      h1([.text('Cabañas')]),
    ]);
  }
}
