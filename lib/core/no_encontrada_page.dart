import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

/// Página `/404.html`. Firebase Hosting (y `serve` en el CI) la muestran
/// cuando una URL no existe, por ejemplo una cabaña que no está en el catálogo.
class NoEncontradaPage extends StatelessComponent {
  const NoEncontradaPage({super.key});

  @override
  Component build(BuildContext context) {
    return main_(classes: 'pagina', [
      Document.head(title: 'Página no encontrada – Tree Tops Lodge', meta: {'robots': 'noindex'}),
      h1([.text('Página no encontrada')]),
      p([.text('La página que buscas no existe o cambió de dirección.')]),
      p([
        a(href: '/cabanas', [.text('Cabañas')]),
      ]),
    ]);
  }
}
