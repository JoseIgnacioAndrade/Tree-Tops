import '../../../../core/domain/result.dart';
import '../entities/reserva_gestionada.dart';
import '../entities/sesion_familia.dart';
import '../repositories/panel_repository.dart';

/// Las solicitudes del panel, separadas por estado.
class SolicitudesPanel {
  const SolicitudesPanel({required this.pendientes, required this.aprobadas, required this.rechazadas});

  final List<ReservaGestionada> pendientes;
  final List<ReservaGestionada> aprobadas;
  final List<ReservaGestionada> rechazadas;
}

/// Lista las solicitudes de cada estado, ordenadas por fecha de llegada y, si
/// empatan, por nombre (criterio 4). Se ordena aquí para no necesitar un
/// índice compuesto en Firestore.
class ListarSolicitudes {
  const ListarSolicitudes(this._panel);

  final PanelRepository _panel;

  Future<Result<SolicitudesPanel>> call(SesionFamilia sesion) async {
    final listas = <EstadoReserva, List<ReservaGestionada>>{};
    for (final estado in EstadoReserva.values) {
      switch (await _panel.listar(sesion, estado)) {
        case Exito(:final valor):
          listas[estado] = [...valor]..sort(_porLlegada);
        case Fallo(:final error):
          return Fallo(error);
      }
    }
    return Exito(
      SolicitudesPanel(
        pendientes: listas[EstadoReserva.pendiente]!,
        aprobadas: listas[EstadoReserva.aprobada]!,
        rechazadas: listas[EstadoReserva.rechazada]!,
      ),
    );
  }

  static int _porLlegada(ReservaGestionada a, ReservaGestionada b) {
    final porFecha = a.solicitud.rango.llegada.compareTo(b.solicitud.rango.llegada);
    return porFecha != 0 ? porFecha : a.solicitud.nombre.compareTo(b.solicitud.nombre);
  }
}
