import '../../domain/entities/catalogo_cabanas.dart';
import '../../domain/repositories/cabana_repository.dart';
import '../datasources/cabanas_local_data_source.dart';

/// Lee el catálogo una sola vez: durante el build se pide una vez por página.
class CabanaRepositoryImpl implements CabanaRepository {
  CabanaRepositoryImpl(this._fuente);

  final CabanasLocalDataSource _fuente;
  Future<CatalogoCabanas>? _catalogo;

  @override
  Future<CatalogoCabanas> obtenerCatalogo() => _catalogo ??= _fuente.leer().then((modelo) => modelo.aEntidad());
}
