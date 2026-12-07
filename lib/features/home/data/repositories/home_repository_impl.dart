import '../../domain/entities/contenido_home.dart';
import '../../domain/repositories/home_repository.dart';
import '../datasources/home_local_data_source.dart';

class HomeRepositoryImpl implements HomeRepository {
  const HomeRepositoryImpl(this._fuente);

  final HomeLocalDataSource _fuente;

  @override
  Future<ContenidoHome> obtenerContenido() async => (await _fuente.leer()).aEntidad();
}
