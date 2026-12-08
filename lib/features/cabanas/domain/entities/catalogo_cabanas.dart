import 'package:equatable/equatable.dart';

import '../../../../core/domain/seo.dart';
import 'cabana.dart';

/// Todas las cabañas, los metadatos de la página `/cabanas` y hasta cuántos
/// meses hacia adelante se puede consultar la disponibilidad (spec 003).
class CatalogoCabanas extends Equatable {
  CatalogoCabanas({required List<Cabana> cabanas, required this.seo, this.mesesHaciaAdelante = 12})
    : cabanas = List.unmodifiable(cabanas) {
    if (mesesHaciaAdelante < 1) {
      throw ArgumentError.value(mesesHaciaAdelante, 'mesesHaciaAdelante', 'Debe ser al menos 1');
    }
    final ids = <String>{};
    for (final cabana in cabanas) {
      if (!ids.add(cabana.id)) throw ArgumentError.value(cabana.id, 'cabanas', 'Id de cabaña repetido');
    }
  }

  final List<Cabana> cabanas;
  final Seo seo;
  final int mesesHaciaAdelante;

  /// La estadía mínima más corta entre las cabañas (lo que se anuncia como
  /// "Desde N noches"), o `null` si no hay cabañas.
  int? get estadiaMinimaNoches {
    if (cabanas.isEmpty) return null;
    return cabanas.map((c) => c.estadiaMinimaNoches).reduce((a, b) => a < b ? a : b);
  }

  /// La cabaña con ese [id], o `null` si no existe.
  Cabana? buscar(String id) {
    for (final cabana in cabanas) {
      if (cabana.id == id) return cabana;
    }
    return null;
  }

  @override
  List<Object?> get props => [cabanas, seo, mesesHaciaAdelante];
}
