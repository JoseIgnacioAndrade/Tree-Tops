import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';
import 'package:jaspr_router/jaspr_router.dart';

import '../core/header.dart';

/// Componente raíz del sitio: cabecera y rutas.
///
/// Con rutas multi-page, este componente solo se construye en el servidor
/// durante el pre-render; nunca se ejecuta en el navegador.
class App extends StatelessComponent {
  const App({super.key});

  @override
  Component build(BuildContext context) {
    return div(classes: 'main', [
      const Header(),
      Router(
        routes: [
          Route(path: '/', title: 'Inicio', builder: (context, state) => main_([])),
        ],
      ),
    ]);
  }

  @css
  static List<StyleRule> get styles => [
    css('.main', [
      css('&').styles(
        display: .flex,
        minHeight: 100.vh,
        flexDirection: .column,
      ),
    ]),
  ];
}
