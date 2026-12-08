import 'package:equatable/equatable.dart';

import '../../../reservas/domain/entities/solicitud_reserva.dart';

/// Estado de una solicitud de reserva (spec 005). Se guarda con este nombre.
enum EstadoReserva { pendiente, aprobada, rechazada }

/// Una solicitud (spec 004) tal como la ve la familia en el panel.
class ReservaGestionada extends Equatable {
  const ReservaGestionada({required this.solicitud, required this.estado});

  final SolicitudReserva solicitud;
  final EstadoReserva estado;

  @override
  List<Object?> get props => [solicitud, estado];
}
