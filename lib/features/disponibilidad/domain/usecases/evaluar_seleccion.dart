import '../../../../core/domain/fecha.dart';
import '../../../../core/domain/rango_fechas.dart';
import '../entities/seleccion.dart';

/// Qué significa la selección actual para el huésped.
sealed class EstadoSeleccion {
  const EstadoSeleccion();
}

final class SinSeleccion extends EstadoSeleccion {
  const SinSeleccion();
}

final class SoloLlegada extends EstadoSeleccion {
  const SoloLlegada(this.llegada);

  final Fecha llegada;
}

final class Valida extends EstadoSeleccion {
  const Valida(this.rango);

  final RangoFechas rango;
}

final class MenorQueMinimo extends EstadoSeleccion {
  const MenorQueMinimo(this.rango, this.minimo);

  final RangoFechas rango;
  final int minimo;
}

final class ConNochesOcupadas extends EstadoSeleccion {
  const ConNochesOcupadas(this.rango);

  final RangoFechas rango;
}

/// Evalúa una selección contra las noches ocupadas y la estadía mínima.
///
/// La salida no es una noche: puede coincidir con una noche ocupada.
/// Las noches ocupadas se revisan antes que el mínimo (es el motivo más importante).
class EvaluarSeleccion {
  const EvaluarSeleccion();

  EstadoSeleccion call(Seleccion seleccion, {required Set<Fecha> ocupadas, required int estadiaMinimaNoches}) {
    final llegada = seleccion.llegada;
    final salida = seleccion.salida;
    if (llegada == null) return const SinSeleccion();
    if (salida == null) return SoloLlegada(llegada);

    final rango = RangoFechas(llegada: llegada, salida: salida);
    if (rango.cadaNoche.any(ocupadas.contains)) return ConNochesOcupadas(rango);
    if (rango.noches < estadiaMinimaNoches) return MenorQueMinimo(rango, estadiaMinimaNoches);
    return Valida(rango);
  }
}
