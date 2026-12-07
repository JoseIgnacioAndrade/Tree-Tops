import '../../../../core/domain/fallos.dart';
import '../../../../core/domain/result.dart';
import '../entities/reserva_gestionada.dart';
import '../entities/sesion_familia.dart';
import '../repositories/panel_repository.dart';

/// Aprueba una solicitud pendiente y ocupa sus noches (criterios 6 y 7).
///
/// La garantía contra el *overbooking* la da el commit atómico del
/// repositorio; si falla por noches ocupadas, aquí solo se averigua cuáles
/// para mostrar un mensaje útil.
class AprobarSolicitud {
  const AprobarSolicitud(this._panel);

  final PanelRepository _panel;

  Future<Result<void>> call(SesionFamilia sesion, ReservaGestionada reserva) async {
    if (reserva.estado != EstadoReserva.pendiente) {
      return const Fallo(ErrorInesperado('Solo se aprueban solicitudes pendientes'));
    }
    final resultado = await _panel.aprobar(sesion, reserva);
    if (resultado case Fallo(error: NochesOcupadas())) {
      final solicitud = reserva.solicitud;
      return switch (await _panel.nochesOcupadas(solicitud.cabanaId, solicitud.rango.cadaNoche)) {
        Exito(:final valor) => Fallo(NochesOcupadas(valor)),
        Fallo() => const Fallo(NochesOcupadas({})),
      };
    }
    return resultado;
  }
}
