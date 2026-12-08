import '../../../../core/domain/result.dart';
import '../entities/solicitud_reserva.dart';

/// Dónde se guardan las solicitudes de reserva.
abstract interface class ReservaRepository {
  /// Guarda [solicitud] como *pendiente*. Si ya existe una con el mismo id
  /// (doble envío), también es [Exito]: nunca se duplica.
  Future<Result<void>> crear(SolicitudReserva solicitud);
}
