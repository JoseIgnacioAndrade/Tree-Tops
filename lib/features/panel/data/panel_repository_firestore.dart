import '../../../core/data/firestore_rest_client.dart';
import '../../../core/domain/fallos.dart';
import '../../../core/domain/fecha.dart';
import '../../../core/domain/rango_fechas.dart';
import '../../../core/domain/result.dart';
import '../../reservas/domain/entities/solicitud_reserva.dart';
import '../domain/entities/reserva_gestionada.dart';
import '../domain/entities/sesion_familia.dart';
import '../domain/repositories/panel_repository.dart';

/// Datos del panel en Firestore: `admins`, `reservas` y `ocupacion`.
/// Toda operación de la familia va con su token; las reglas deciden.
class PanelRepositoryFirestore implements PanelRepository {
  const PanelRepositoryFirestore(this._cliente);

  final FirestoreRestClient _cliente;

  @override
  Future<Result<bool>> esFamilia(SesionFamilia sesion) async {
    final ruta = 'admins/${sesion.uid}';
    return switch (await _cliente.batchGet([ruta], token: sesion.token)) {
      Exito(:final valor) => Exito(valor.containsKey(ruta)),
      Fallo(:final error) => Fallo(error),
    };
  }

  @override
  Future<Result<List<ReservaGestionada>>> listar(SesionFamilia sesion, EstadoReserva estado) async {
    switch (await _cliente.consultar('reservas', 'estado', estado.name, token: sesion.token)) {
      case Fallo(:final error):
        return Fallo(error);
      case Exito(:final valor):
        try {
          return Exito([for (final MapEntry(:key, :value) in valor.entries) _reserva(key, value)]);
        } on Object catch (error) {
          return Fallo(ErrorInesperado('reserva mal formada: $error'));
        }
    }
  }

  @override
  Future<Result<void>> aprobar(SesionFamilia sesion, ReservaGestionada reserva) async {
    final solicitud = reserva.solicitud;
    final resultado = await _cliente.commit([
      _decision(solicitud.id, EstadoReserva.aprobada),
      for (final noche in solicitud.rango.cadaNoche)
        CrearDocumento(_rutaNoche(solicitud.cabanaId, noche), {
          'cabanaId': solicitud.cabanaId,
          'fecha': noche.toString(),
          'reservaId': solicitud.id,
        }),
    ], token: sesion.token);
    return switch (resultado) {
      Fallo(error: PrecondicionFallida()) => const Fallo(NochesOcupadas({})),
      _ => resultado,
    };
  }

  @override
  Future<Result<void>> rechazar(SesionFamilia sesion, ReservaGestionada reserva) =>
      _cliente.commit([_decision(reserva.solicitud.id, EstadoReserva.rechazada)], token: sesion.token);

  @override
  Future<Result<Set<Fecha>>> nochesOcupadas(String cabanaId, List<Fecha> noches) async {
    final rutas = {for (final noche in noches) _rutaNoche(cabanaId, noche): noche};
    return switch (await _cliente.batchGet(rutas.keys.toList())) {
      Exito(:final valor) => Exito({for (final ruta in valor.keys) ?rutas[ruta]}),
      Fallo(:final error) => Fallo(error),
    };
  }

  static ActualizarCampos _decision(String id, EstadoReserva estado) =>
      ActualizarCampos('reservas/$id', {'estado': estado.name}, marcasDeTiempoDelServidor: ['decididaEn']);

  static String _rutaNoche(String cabanaId, Fecha noche) => 'ocupacion/${cabanaId}_$noche';

  static ReservaGestionada _reserva(String ruta, Map<String, Object?> campos) => ReservaGestionada(
    solicitud: SolicitudReserva(
      id: ruta.substring(ruta.indexOf('/') + 1),
      cabanaId: campos['cabanaId']! as String,
      rango: RangoFechas(
        llegada: Fecha.parse(campos['llegada']! as String),
        salida: Fecha.parse(campos['salida']! as String),
      ),
      huespedes: campos['huespedes']! as int,
      nombre: campos['nombre']! as String,
      correo: campos['correo'] as String? ?? '',
      telefono: campos['telefono'] as String? ?? '',
      mensaje: campos['mensaje'] as String? ?? '',
    ),
    estado: EstadoReserva.values.byName(campos['estado']! as String),
  );
}
