import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

import '../../../disponibilidad/presentation/components/disponibilidad_calendario.dart';
import '../../domain/entities/cabana.dart';

/// Destino del enlace "Consultar disponibilidad": contiene el calendario
/// interactivo de la spec 003.
class SeccionDisponibilidad extends StatelessComponent {
  const SeccionDisponibilidad({required this.cabana, required this.mesesHaciaAdelante, super.key});

  final Cabana cabana;
  final int mesesHaciaAdelante;

  @override
  Component build(BuildContext context) {
    return section(id: 'disponibilidad', [
      h2([.text('Disponibilidad')]),
      DisponibilidadCalendario(
        cabanaId: cabana.id,
        estadiaMinimaNoches: cabana.estadiaMinimaNoches,
        mesesHaciaAdelante: mesesHaciaAdelante,
        enlaceAirbnb: cabana.airbnb?.toString(),
      ),
    ]);
  }
}
