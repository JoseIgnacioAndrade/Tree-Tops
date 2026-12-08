import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

/// Destino del enlace "Consultar disponibilidad". El calendario interactivo
/// (`@client`) lo agrega la spec 003 dentro de esta sección.
class SeccionDisponibilidad extends StatelessComponent {
  const SeccionDisponibilidad({super.key});

  @override
  Component build(BuildContext context) {
    return section(id: 'disponibilidad', [
      h2([.text('Disponibilidad')]),
      p([.text('Muy pronto podrás consultar aquí las fechas libres de esta cabaña.')]),
    ]);
  }
}
