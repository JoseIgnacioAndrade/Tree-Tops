import '../../../../core/domain/fallos.dart';
import '../../../../core/domain/result.dart';
import '../entities/reserva_gestionada.dart';
import '../entities/sesion_familia.dart';
import '../repositories/panel_repository.dart';

/// Rechaza una solicitud pendiente; no ocupa noches (criterio 8).
class RechazarSolicitud {
  const RechazarSolicitud(this._panel);

  final PanelRepository _panel;

  Future<Result<void>> call(SesionFamilia sesion, ReservaGestionada reserva) async {
    if (reserva.estado != EstadoReserva.pendiente) {
      return const Fallo(ErrorInesperado('Solo se rechazan solicitudes pendientes'));
    }
    return _panel.rechazar(sesion, reserva);
  }
}
