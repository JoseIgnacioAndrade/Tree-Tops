import 'package:get_it/get_it.dart';

/// Composition root del sitio: el único lugar donde se conectan las
/// implementaciones de `data/` con las interfaces de `domain/`.
final GetIt sl = GetIt.instance;

/// Registra las dependencias de todas las features.
///
/// Se llama una sola vez desde `main.server.dart`, antes de `runApp`.
/// Cada feature agrega aquí sus registros, por ejemplo (spec 001-home):
///
/// ```dart
/// sl
///   ..registerLazySingleton<HomeLocalDataSource>(HomeLocalDataSource.new)
///   ..registerLazySingleton<HomeRepository>(() => HomeRepositoryImpl(sl()))
///   ..registerFactory(() => ObtenerContenidoHome(sl()));
/// ```
void configurarDependencias() {}
