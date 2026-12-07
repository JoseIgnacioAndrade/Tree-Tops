import 'package:equatable/equatable.dart';

import 'fecha.dart';

/// Una estadía: de [llegada] a [salida]. La salida **no** es una noche
/// ocupada (del 10 al 12 son 2 noches: la del 10 y la del 11).
class RangoFechas extends Equatable {
  RangoFechas({required this.llegada, required this.salida}) {
    if (salida <= llegada) {
      throw ArgumentError('La salida ($salida) debe ser posterior a la llegada ($llegada)');
    }
  }

  final Fecha llegada;
  final Fecha salida;

  int get noches => llegada.diasHasta(salida);

  /// Cada noche ocupada por la estadía.
  List<Fecha> get cadaNoche => [
    for (var noche = llegada; noche < salida; noche = noche.siguiente()) noche,
  ];

  @override
  List<Object?> get props => [llegada, salida];
}
