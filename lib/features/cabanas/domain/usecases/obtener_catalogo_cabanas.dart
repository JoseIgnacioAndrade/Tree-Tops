import '../entities/catalogo_cabanas.dart';
import '../repositories/cabana_repository.dart';

/// Obtiene todas las cabañas. Corre solo en el build: si el contenido es
/// inválido, el error se propaga y el build falla (plan 002).
class ObtenerCatalogoCabanas {
  const ObtenerCatalogoCabanas(this._repositorio);

  final CabanaRepository _repositorio;

  Future<CatalogoCabanas> call() => _repositorio.obtenerCatalogo();
}
