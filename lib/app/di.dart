import 'package:get_it/get_it.dart';
import 'package:http/http.dart' as http;

import '../core/data/firestore_rest_client.dart';

import '../features/cabanas/data/datasources/cabanas_local_data_source.dart';
import '../features/cabanas/data/repositories/cabana_repository_impl.dart';
import '../features/cabanas/domain/repositories/cabana_repository.dart';
import '../features/cabanas/domain/usecases/obtener_cabana.dart';
import '../features/cabanas/domain/usecases/obtener_catalogo_cabanas.dart';
import '../features/home/data/datasources/home_local_data_source.dart';
import '../features/home/data/repositories/home_repository_impl.dart';
import '../features/home/domain/repositories/home_repository.dart';
import '../features/home/domain/usecases/obtener_contenido_home.dart';
import '../features/sincronizacion/data/calendario_airbnb_http.dart';
import '../features/sincronizacion/data/ocupacion_firestore.dart';
import '../features/sincronizacion/domain/repositories/calendario_externo_repository.dart';
import '../features/sincronizacion/domain/repositories/ocupacion_repository.dart';
import '../features/sincronizacion/domain/usecases/sincronizar_calendario_externo.dart';
import 'configuracion_sincronizacion.dart';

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

/// Feature 007 – Sincronización con Airbnb. Solo la usa `bin/sincronizar_airbnb.dart`
/// (GitHub Actions); el sitio nunca la registra ni conoce los enlaces.
///
/// [cliente] ya lleva el token de la cuenta de servicio en producción.
void configurarSincronizacion({required http.Client cliente, required ConfiguracionSincronizacion config}) {
  if (sl.isRegistered<SincronizarCalendarioExterno>()) return;
  sl
    ..registerLazySingleton<CalendarioExternoRepository>(() => CalendarioAirbnbHttp(cliente, enlaces: config.enlaces))
    ..registerLazySingleton<OcupacionRepository>(
      () => OcupacionFirestore(
        FirestoreRestClient(cliente, urlBase: config.urlFirestore, proyecto: config.proyecto),
        token: config.tokenEmulador,
      ),
    )
    ..registerFactory(() => SincronizarCalendarioExterno(sl(), sl()));
}
