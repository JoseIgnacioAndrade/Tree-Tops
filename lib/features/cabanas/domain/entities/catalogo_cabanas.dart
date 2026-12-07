import 'package:equatable/equatable.dart';

import '../../../../core/domain/seo.dart';
import 'cabana.dart';

/// Todas las cabañas y los metadatos de la página `/cabanas`.
class CatalogoCabanas extends Equatable {
  CatalogoCabanas({required List<Cabana> cabanas, required this.seo}) : cabanas = List.unmodifiable(cabanas) {
    final ids = <String>{};
    for (final cabana in cabanas) {
      if (!ids.add(cabana.id)) throw ArgumentError.value(cabana.id, 'cabanas', 'Id de cabaña repetido');
    }
  }

  final List<Cabana> cabanas;
  final Seo seo;

  /// La cabaña con ese [id], o `null` si no existe.
  Cabana? buscar(String id) {
    for (final cabana in cabanas) {
      if (cabana.id == id) return cabana;
    }
    return null;
  }

  @override
  List<Object?> get props => [cabanas, seo];
}
