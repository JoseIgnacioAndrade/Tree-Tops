import 'package:equatable/equatable.dart';

import '../../../../core/domain/fecha.dart';
import '../../../../core/domain/rango_fechas.dart';
import 'cabana_reservable.dart';

/// La cabaña y las fechas que el huésped eligió en la disponibilidad (spec 003).
class EstadiaElegida extends Equatable {
  const EstadiaElegida({required this.cabana, required this.rango});

  final CabanaReservable cabana;
  final RangoFechas rango;

  @override
  List<Object?> get props => [cabana, rango];
}

/// Los parámetros `?cabana=&llegada=&salida=` de `/reservar`, tal como llegan.
class ParametrosReserva {
  const ParametrosReserva({this.cabana, this.llegada, this.salida});

  final String? cabana;
  final String? llegada;
  final String? salida;

  /// La estadía elegida, o `null` si falta algo o no es válido (criterio 9):
  /// cabaña inexistente, fechas mal escritas, llegada pasada, salida que no es
  /// posterior a la llegada o menos noches que la estadía mínima.
  EstadiaElegida? interpretar(List<CabanaReservable> cabanas, {required Fecha hoy}) {
    final cabana = cabanas.where((c) => c.id == this.cabana).firstOrNull;
    final llegada = _fecha(this.llegada);
    final salida = _fecha(this.salida);
    if (cabana == null || llegada == null || salida == null) return null;
    if (llegada < hoy || salida <= llegada) return null;

    final rango = RangoFechas(llegada: llegada, salida: salida);
    if (rango.noches < cabana.estadiaMinimaNoches) return null;
    return EstadiaElegida(cabana: cabana, rango: rango);
  }

  static Fecha? _fecha(String? texto) {
    if (texto == null) return null;
    try {
      return Fecha.parse(texto);
    } on FormatException {
      return null;
    }
  }
}
