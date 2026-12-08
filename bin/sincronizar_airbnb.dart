// Sincroniza los calendarios de Airbnb con las noches ocupadas del sitio (spec 007).
//
// En GitHub Actions (cada hora): .github/workflows/sincronizar-airbnb.yml
// En local, contra Firebase Emulator (con `npm run emulador` corriendo):
//   dart run bin/sincronizar_airbnb.dart --env-file .env --emulador 127.0.0.1:8085 --proyecto demo-treetops
//
// Nunca imprime los enlaces de Airbnb: solo la cabaña y cuántas noches cambiaron.
import 'dart:io';

import 'package:googleapis_auth/auth_io.dart';
import 'package:http/http.dart' as http;
import 'package:tree_tops_web/app/configuracion_sincronizacion.dart';
import 'package:tree_tops_web/app/di.dart';
import 'package:tree_tops_web/core/domain/fallos.dart';
import 'package:tree_tops_web/core/domain/fecha.dart';
import 'package:tree_tops_web/core/domain/result.dart';
import 'package:tree_tops_web/features/cabanas/domain/usecases/obtener_catalogo_cabanas.dart';
import 'package:tree_tops_web/features/sincronizacion/domain/usecases/sincronizar_calendario_externo.dart';

Future<void> main(List<String> argumentos) async {
  configurarDependencias();
  final cabanas = [for (final cabana in (await sl<ObtenerCatalogoCabanas>()()).cabanas) cabana.id];

  final ConfiguracionSincronizacion config;
  try {
    config = ConfiguracionSincronizacion.desde(
      argumentos: argumentos,
      entorno: Platform.environment,
      cabanas: cabanas,
      leerArchivo: (ruta) => File(ruta).readAsStringSync(),
    );
  } on FormatException catch (error) {
    stderr.writeln('Configuración inválida: ${error.message}');
    exitCode = 2;
    return;
  } on FileSystemException catch (error) {
    stderr.writeln('No se pudo leer ${error.path}');
    exitCode = 2;
    return;
  }

  if (config.enlaces.isEmpty) {
    stdout.writeln('Ninguna cabaña tiene calendario de Airbnb configurado: no hay nada que sincronizar.');
    return;
  }

  final http.Client cliente;
  try {
    cliente = config.cuentaDeServicio == null
        ? http.Client()
        : await clientViaServiceAccount(ServiceAccountCredentials.fromJson(config.cuentaDeServicio), [
            'https://www.googleapis.com/auth/datastore',
          ]);
  } on Object {
    // El detalle podría incluir parte de la clave: no se imprime.
    stderr.writeln('No se pudo usar FIREBASE_SERVICE_ACCOUNT (¿es el JSON de una cuenta de servicio válida?)');
    exitCode = 2;
    return;
  }

  try {
    configurarSincronizacion(cliente: cliente, config: config);
    final sincronizar = sl<SincronizarCalendarioExterno>();
    // GitHub Actions corre en UTC; las noches son de Ecuador (UTC−5).
    final hoy = config.hoy ?? Fecha.desde(DateTime.now().toUtc().subtract(const Duration(hours: 5)));

    var fallidas = 0;
    for (final cabana in cabanas) {
      if (!config.enlaces.containsKey(cabana)) {
        stdout.writeln('$cabana: sin calendario de Airbnb, se omite');
        continue;
      }
      switch (await sincronizar(cabana, hoy: hoy)) {
        case Exito(:final valor):
          stdout.writeln(valor);
        case Fallo(:final error):
          fallidas++;
          stderr.writeln('$cabana: ERROR, sus noches quedan como estaban (${_describir(error)})');
      }
    }
    if (fallidas > 0) exitCode = 1;
  } finally {
    cliente.close();
  }
}

String _describir(FalloApp error) => switch (error) {
  SinConexion() => 'sin conexión o sin respuesta a tiempo',
  SesionExpirada() => 'Firestore rechazó la credencial',
  ErrorInesperado(:final detalle) => detalle,
  _ => error.runtimeType.toString(),
};
