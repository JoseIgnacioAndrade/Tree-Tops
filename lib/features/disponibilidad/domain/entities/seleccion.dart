import 'package:equatable/equatable.dart';

import '../../../../core/domain/fecha.dart';

/// Fechas que el huésped va marcando en el calendario.
class Seleccion extends Equatable {
  const Seleccion({this.llegada, this.salida});

  const Seleccion.vacia() : llegada = null, salida = null;

  final Fecha? llegada;
  final Fecha? salida;

  /// Aplica un clic en [dia]:
  /// - sin llegada, o con el rango ya completo → [dia] es una nueva llegada;
  /// - con llegada y [dia] posterior → [dia] es la salida;
  /// - con llegada y [dia] igual o anterior → [dia] es la nueva llegada.
  Seleccion elegir(Fecha dia) {
    final llegada = this.llegada;
    if (llegada == null || salida != null || dia <= llegada) return Seleccion(llegada: dia);
    return Seleccion(llegada: llegada, salida: dia);
  }

  @override
  List<Object?> get props => [llegada, salida];
}
