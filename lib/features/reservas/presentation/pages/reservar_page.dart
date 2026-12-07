import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

import '../components/formulario_reserva.dart';

/// Página `/reservar?cabana=<id>&llegada=AAAA-MM-DD&salida=AAAA-MM-DD` (spec 004).
///
/// Es estática: los parámetros los lee el formulario en el navegador.
/// `noindex` porque es una página de flujo, no de contenido.
class ReservarPage extends StatelessComponent {
  const ReservarPage({required this.cabanasJson, super.key});

  /// Resumen del catálogo (ver `cabanasReservablesAJson`).
  final String cabanasJson;

  @override
  Component build(BuildContext context) {
    return main_(classes: 'pagina', [
      Document.head(
        title: 'Solicitar reserva – Tree Tops Lodge',
        meta: {
          'description': 'Envía tu solicitud de reserva a la familia de Tree Tops.',
          'robots': 'noindex',
        },
      ),
      h1([.text('Solicitar reserva')]),
      FormularioReserva(cabanasJson: cabanasJson),
    ]);
  }
}
