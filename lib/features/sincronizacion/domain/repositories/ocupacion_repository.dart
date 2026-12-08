import '../../../../core/domain/fecha.dart';
import '../../../../core/domain/result.dart';
import '../entities/origen_noche.dart';

/// Noches ocupadas guardadas en el sitio, vistas por el sincronizador.
abstract interface class OcupacionRepository {
  /// Todas las noches ocupadas de [cabanaId], con su origen.
  Future<Result<Map<Fecha, OrigenNoche>>> noches(String cabanaId);

  /// Ocupa [agregar] como noches de Airbnb y libera [quitar] (que deben ser de Airbnb).
  Future<Result<void>> aplicar(String cabanaId, {required Set<Fecha> agregar, required Set<Fecha> quitar});
}
