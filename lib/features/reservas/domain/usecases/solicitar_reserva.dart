import '../../../../core/domain/fallos.dart';
import '../../../../core/domain/fecha.dart';
import '../../../../core/domain/mes.dart';
import '../../../../core/domain/result.dart';
import '../../../disponibilidad/domain/repositories/disponibilidad_repository.dart';
import '../entities/datos_solicitud.dart';
import '../entities/parametros_reserva.dart';
import '../entities/solicitud_reserva.dart';
import '../repositories/reserva_repository.dart';
import 'validar_solicitud.dart';

/// Envía una solicitud de reserva (spec 004). Corre en el navegador.
///
/// 1. Valida los datos ([DatosInvalidos]).
/// 2. Vuelve a consultar las noches, por si se ocuparon mientras el huésped
///    llenaba el formulario ([FechasNoDisponibles], criterio 8). Es un aviso: la
///    garantía contra reservas dobles está en la aprobación (spec 005).
/// 3. La guarda como *pendiente*.
class SolicitarReserva {
  const SolicitarReserva({
    required ValidarSolicitud validar,
    required DisponibilidadRepository disponibilidad,
    required ReservaRepository reservas,
  }) : _validar = validar,
       _disponibilidad = disponibilidad,
       _reservas = reservas;

  final ValidarSolicitud _validar;
  final DisponibilidadRepository _disponibilidad;
  final ReservaRepository _reservas;

  Future<Result<SolicitudReserva>> call({
    required String id,
    required EstadiaElegida estadia,
    required DatosSolicitud datos,
  }) async {
    final errores = _validar(datos, capacidad: estadia.cabana.capacidad);
    if (errores.isNotEmpty) return Fallo(DatosInvalidos(errores));

    final ocupadas = await _nochesOcupadas(estadia);
    switch (ocupadas) {
      case Fallo(:final error):
        return Fallo(error);
      case Exito(valor: final noches) when estadia.rango.cadaNoche.any(noches.contains):
        return const Fallo(FechasNoDisponibles());
      case Exito():
        break;
    }

    final solicitud = SolicitudReserva(
      id: id,
      cabanaId: estadia.cabana.id,
      rango: estadia.rango,
      huespedes: int.parse(datos.huespedes.trim()),
      nombre: datos.nombre.trim(),
      correo: datos.correo.trim(),
      telefono: datos.telefono.trim(),
      mensaje: datos.mensaje.trim(),
    );
    return switch (await _reservas.crear(solicitud)) {
      Exito() => Exito(solicitud),
      Fallo(:final error) => Fallo(error),
    };
  }

  /// Noches ocupadas en todos los meses que abarca la estadía.
  Future<Result<Set<Fecha>>> _nochesOcupadas(EstadiaElegida estadia) async {
    final ultimaNoche = estadia.rango.cadaNoche.last;
    final ocupadas = <Fecha>{};
    for (var mes = Mes.de(estadia.rango.llegada); mes.mesesHasta(Mes.de(ultimaNoche)) >= 0; mes = mes.siguiente()) {
      switch (await _disponibilidad.nochesOcupadas(estadia.cabana.id, mes)) {
        case Exito(:final valor):
          ocupadas.addAll(valor);
        case Fallo(:final error):
          return Fallo(error);
      }
    }
    return Exito(ocupadas);
  }
}
