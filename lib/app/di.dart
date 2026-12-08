import 'package:get_it/get_it.dart';

import '../features/cabanas/data/datasources/cabanas_local_data_source.dart';
import '../features/cabanas/data/repositories/cabana_repository_impl.dart';
import '../features/cabanas/domain/repositories/cabana_repository.dart';
import '../features/cabanas/domain/usecases/obtener_cabana.dart';
import '../features/cabanas/domain/usecases/obtener_catalogo_cabanas.dart';
import '../features/home/data/datasources/home_local_data_source.dart';
import '../features/home/data/repositories/home_repository_impl.dart';
import '../features/home/domain/repositories/home_repository.dart';
import '../features/home/domain/usecases/obtener_contenido_home.dart';

/// Composition root del sitio: el único lugar donde se conectan las
/// implementaciones de `data/` con las interfaces de `domain/`.
final GetIt sl = GetIt.instance;

/// Registra las dependencias de todas las features.
///
/// Se llama una sola vez desde `main.server.dart`, antes de `runApp`.
void configurarDependencias() {
  if (sl.isRegistered<ObtenerContenidoHome>()) return;

  // Feature 001 – Página de inicio
  sl
    ..registerLazySingleton<HomeLocalDataSource>(HomeLocalDataSource.new)
    ..registerLazySingleton<HomeRepository>(() => HomeRepositoryImpl(sl()))
    ..registerFactory(() => ObtenerContenidoHome(sl()));

  // Feature 002 – Cabañas
  sl
    ..registerLazySingleton<CabanasLocalDataSource>(CabanasLocalDataSource.new)
    ..registerLazySingleton<CabanaRepository>(() => CabanaRepositoryImpl(sl()))
    ..registerFactory(() => ObtenerCatalogoCabanas(sl()))
    ..registerFactory(() => ObtenerCabana(sl()));
}
