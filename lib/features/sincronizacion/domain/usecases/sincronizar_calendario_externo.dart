import '../../../../core/domain/fecha.dart';
import '../../../../core/domain/result.dart';
import '../entities/origen_noche.dart';
import '../entities/resumen_sincronizacion.dart';
import '../repositories/calendario_externo_repository.dart';
import '../repositories/ocupacion_repository.dart';

/// Lleva al sitio las noches ocupadas en Airbnb de una cabaña (spec 007).
///
/// Solo mira desde [hoy] hasta [diasHaciaAdelante] días después: agrega las
/// noches de Airbnb que faltan y libera las de Airbnb que ya no están. Las
/// noches de la web y las pasadas nunca cambian. Si algo falla, no escribe
/// nada y devuelve el fallo.
class SincronizarCalendarioExterno {
  const SincronizarCalendarioExterno(this._calendario, this._ocupacion);

  final CalendarioExternoRepository _calendario;
  final OcupacionRepository _ocupacion;

  /// 18 meses: hasta donde se puede reservar con anticipación.
  static const diasHaciaAdelante = 548;

  Future<Result<ResumenSincronizacion>> call(String cabanaId, {required Fecha hoy}) async {
    final Set<Fecha> externas;
    switch (await _calendario.nochesBloqueadas(cabanaId)) {
      case Fallo(:final error):
        return Fallo(error);
      case Exito(:final valor):
        externas = valor;
    }

    final Map<Fecha, OrigenNoche> guardadas;
    switch (await _ocupacion.noches(cabanaId)) {
      case Fallo(:final error):
        return Fallo(error);
      case Exito(:final valor):
        guardadas = valor;
    }

    bool enRango(Fecha noche) {
      final dias = hoy.diasHasta(noche);
      return dias >= 0 && dias < diasHaciaAdelante;
    }

    final agregar = {
      for (final noche in externas)
        if (enRango(noche) && !guardadas.containsKey(noche)) noche,
    };
    final quitar = {
      for (final MapEntry(key: noche, value: origen) in guardadas.entries)
        if (origen == OrigenNoche.airbnb && enRango(noche) && !externas.contains(noche)) noche,
    };
    final resumen = ResumenSincronizacion(cabanaId, agregadas: agregar.length, liberadas: quitar.length);
    if (agregar.isEmpty && quitar.isEmpty) return Exito(resumen);

    return switch (await _ocupacion.aplicar(cabanaId, agregar: agregar, quitar: quitar)) {
      Fallo(:final error) => Fallo(error),
      Exito() => Exito(resumen),
    };
  }
}
