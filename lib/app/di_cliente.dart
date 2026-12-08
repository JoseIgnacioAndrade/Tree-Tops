import 'package:get_it/get_it.dart';
import 'package:http/http.dart' as http;

import '../core/data/firestore_rest_client.dart';
import '../core/data/reloj_del_sistema.dart';
import '../core/domain/reloj.dart';
import '../features/disponibilidad/data/disponibilidad_repository_firestore.dart';
import '../features/disponibilidad/domain/repositories/disponibilidad_repository.dart';
import '../features/disponibilidad/domain/usecases/consultar_disponibilidad.dart';
import '../features/reservas/data/reserva_repository_firestore.dart';
import '../features/reservas/domain/repositories/reserva_repository.dart';
import '../features/reservas/domain/usecases/solicitar_reserva.dart';
import '../features/reservas/domain/usecases/validar_solicitud.dart';

/// Composition root del **navegador** (componentes `@client`).
///
/// Nunca importa `dart:io` ni datasources de `content/`: esos viven en `di.dart`
/// (servidor, build). Ver docs/arquitectura.md, decisión 7.
final GetIt slCliente = GetIt.asNewInstance();

/// URL de la API REST de Firestore. Por defecto, Firebase Emulator; en producción
/// se pasa con `jaspr build --dart-define-client=FIRESTORE_URL=...`.
const _urlFirestore = String.fromEnvironment('FIRESTORE_URL', defaultValue: 'http://127.0.0.1:8085/v1');
const _proyecto = String.fromEnvironment('FIREBASE_PROJECT_ID', defaultValue: 'demo-treetops');

/// Se llama una sola vez desde `main.client.dart`, antes de `runApp`.
void configurarDependenciasCliente() {
  if (slCliente.isRegistered<ConsultarDisponibilidad>()) return;

  slCliente
    ..registerLazySingleton<Reloj>(() => const RelojDelSistema())
    ..registerLazySingleton<FirestoreRestClient>(
      () => FirestoreRestClient(http.Client(), urlBase: _urlFirestore, proyecto: _proyecto),
    )
    // Feature 003 – Disponibilidad
    ..registerLazySingleton<DisponibilidadRepository>(() => DisponibilidadRepositoryFirestore(slCliente()))
    ..registerFactory(() => ConsultarDisponibilidad(slCliente()))
    // Feature 004 – Reservas
    ..registerLazySingleton<ReservaRepository>(() => ReservaRepositoryFirestore(slCliente()))
    ..registerFactory(
      () => SolicitarReserva(
        validar: const ValidarSolicitud(),
        disponibilidad: slCliente(),
        reservas: slCliente(),
      ),
    );
}
