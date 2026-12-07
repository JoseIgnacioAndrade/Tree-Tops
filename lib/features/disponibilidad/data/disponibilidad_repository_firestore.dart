import '../../../core/data/firestore_rest_client.dart';
import '../../../core/domain/fallos.dart';
import '../../../core/domain/fecha.dart';
import '../../../core/domain/mes.dart';
import '../../../core/domain/result.dart';
import '../domain/repositories/disponibilidad_repository.dart';

/// Lee `ocupacion/{cabanaId}_{AAAA-MM-DD}` con un `batchGet` por mes:
/// sin consultas ni índices, y las reglas solo necesitan permitir `get`.
class DisponibilidadRepositoryFirestore implements DisponibilidadRepository {
  const DisponibilidadRepositoryFirestore(this._cliente);

  final FirestoreRestClient _cliente;

  @override
  Future<Result<Set<Fecha>>> nochesOcupadas(String cabanaId, Mes mes) async {
    final resultado = await _cliente.batchGet([for (final dia in mes.dias) 'ocupacion/${cabanaId}_$dia']);
    switch (resultado) {
      case Fallo(:final error):
        return Fallo(error);
      case Exito(valor: final documentos):
        try {
          return Exito({for (final campos in documentos.values) Fecha.parse(campos['fecha'] as String)});
        } on Object catch (error) {
          return Fallo(ErrorInesperado('ocupacion con fecha inválida: $error'));
        }
    }
  }
}
