import 'package:equatable/equatable.dart';

import 'fecha.dart';

/// Un mes del calendario (año y mes).
class Mes extends Equatable {
  Mes(this.anio, this.mes) {
    if (mes < 1 || mes > 12) throw ArgumentError.value(mes, 'mes', 'Debe estar entre 1 y 12');
  }

  factory Mes.de(Fecha fecha) => Mes(fecha.anio, fecha.mes);

  final int anio;
  final int mes;

  List<Fecha> get dias {
    final resultado = <Fecha>[];
    for (var dia = Fecha(anio, mes, 1); dia.mes == mes; dia = dia.siguiente()) {
      resultado.add(dia);
    }
    return resultado;
  }

  /// Lunes = 1 … domingo = 7.
  int get diaSemanaDelPrimero => Fecha(anio, mes, 1).diaSemana;

  Mes siguiente() => mes == 12 ? Mes(anio + 1, 1) : Mes(anio, mes + 1);

  Mes anterior() => mes == 1 ? Mes(anio - 1, 12) : Mes(anio, mes - 1);

  bool contiene(Fecha fecha) => fecha.anio == anio && fecha.mes == mes;

  /// Meses desde este hasta [otro] (negativo si [otro] es anterior).
  int mesesHasta(Mes otro) => (otro.anio - anio) * 12 + (otro.mes - mes);

  @override
  List<Object?> get props => [anio, mes];
}
