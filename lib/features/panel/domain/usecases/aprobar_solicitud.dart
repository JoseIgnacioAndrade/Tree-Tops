import '../../../../core/domain/fallos.dart';
import '../../../../core/domain/fecha.dart';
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
    return switch (resultado) {
      Fallo(error: NochesOcupadas()) => Fallo(NochesOcupadas(await _ocupadas(reserva) ?? const {})),
      // En producción las reglas pueden rechazar (403) antes de revisar la
      // precondición: si hay noches ocupadas, el conflicto es la causa.
      Fallo(error: ErrorInesperado()) => switch (await _ocupadas(reserva)) {
        final ocupadas? when ocupadas.isNotEmpty => Fallo(NochesOcupadas(ocupadas)),
        _ => resultado,
      },
      _ => resultado,
    };
  }

  /// Noches de [reserva] que ya están ocupadas; `null` si no se pudo consultar.
  Future<Set<Fecha>?> _ocupadas(ReservaGestionada reserva) async {
    final solicitud = reserva.solicitud;
    return switch (await _panel.nochesOcupadas(solicitud.cabanaId, solicitud.rango.cadaNoche)) {
      Exito(:final valor) => valor,
      Fallo() => null,
    };
  }
}
