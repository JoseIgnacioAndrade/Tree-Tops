import '../entities/cabana.dart';
import '../repositories/cabana_repository.dart';

/// Obtiene una cabaña por su id, o `null` si no existe.
class ObtenerCabana {
  const ObtenerCabana(this._repositorio);

  final CabanaRepository _repositorio;

  Future<Cabana?> call(String id) async => (await _repositorio.obtenerCatalogo()).buscar(id);
}
