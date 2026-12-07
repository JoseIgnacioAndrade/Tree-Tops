import '../entities/catalogo_cabanas.dart';

/// Fuente de las cabañas del lodge.
abstract interface class CabanaRepository {
  Future<CatalogoCabanas> obtenerCatalogo();
}
