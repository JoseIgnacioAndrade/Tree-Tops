import '../core/domain/fecha.dart';

/// Variable de entorno con el enlace iCal de Airbnb de una cabaña:
/// `cabana-ilalo` → `AIRBNB_ICAL_CABANA_ILALO`.
String variableDeCabana(String cabanaId) => 'AIRBNB_ICAL_${cabanaId.toUpperCase().replaceAll('-', '_')}';

/// Configuración de `bin/sincronizar_airbnb.dart` (spec 007).
///
/// Viene de las variables de entorno (en GitHub Actions, de los Secrets) y de
/// estos argumentos:
/// - `--env-file <ruta>`: lee además un archivo `.env` (uso local; las
///   variables del entorno tienen prioridad).
/// - `--emulador <host:puerto>`: usa Firebase Emulator (igual que la variable
///   `FIRESTORE_EMULATOR_HOST`).
/// - `--proyecto <id>`: igual que `FIREBASE_PROJECT_ID`.
/// - `--hoy <AAAA-MM-DD>`: fecha desde la que se sincroniza (pruebas).
///
/// Ningún mensaje de error incluye el valor de un enlace: solo el nombre de la variable.
class ConfiguracionSincronizacion {
  const ConfiguracionSincronizacion({
    required this.urlFirestore,
    required this.proyecto,
    required this.enlaces,
    this.tokenEmulador,
    this.cuentaDeServicio,
    this.hoy,
  });

  factory ConfiguracionSincronizacion.desde({
    required List<String> argumentos,
    required Map<String, String> entorno,
    required List<String> cabanas,
    required String Function(String ruta) leerArchivo,
  }) {
    final opciones = _opciones(argumentos);
    final variables = {
      if (opciones['env-file'] case final ruta?) ..._leerEnv(leerArchivo(ruta)),
      for (final MapEntry(:key, :value) in entorno.entries)
        if (value.isNotEmpty) key: value,
    };

    final proyecto = opciones['proyecto'] ?? variables['FIREBASE_PROJECT_ID'];
    if (proyecto == null) throw const FormatException('Falta FIREBASE_PROJECT_ID (o --proyecto)');

    final emulador = opciones['emulador'] ?? variables['FIRESTORE_EMULATOR_HOST'];
    final cuentaDeServicio = emulador == null ? variables['FIREBASE_SERVICE_ACCOUNT'] : null;
    if (emulador == null && cuentaDeServicio == null) {
      throw const FormatException('Falta FIREBASE_SERVICE_ACCOUNT (o --emulador para Firebase Emulator)');
    }

    final hoy = switch (opciones['hoy']) {
      null => null,
      final texto => Fecha.parse(texto),
    };

    final enlaces = <String, Uri>{};
    for (final cabana in cabanas) {
      final variable = variableDeCabana(cabana);
      final valor = variables[variable];
      if (valor == null) continue;
      final enlace = Uri.tryParse(valor);
      if (enlace == null || !{'http', 'https'}.contains(enlace.scheme) || enlace.host.isEmpty) {
        throw FormatException('$variable no es un enlace http(s) válido');
      }
      enlaces[cabana] = enlace;
    }

    return ConfiguracionSincronizacion(
      urlFirestore: emulador == null ? 'https://firestore.googleapis.com/v1' : 'http://$emulador/v1',
      proyecto: proyecto,
      enlaces: enlaces,
      tokenEmulador: emulador == null ? null : 'owner',
      cuentaDeServicio: cuentaDeServicio,
      hoy: hoy,
    );
  }

  final String urlFirestore;
  final String proyecto;

  /// Id de la cabaña → enlace iCal secreto. Las cabañas sin enlace no están.
  final Map<String, Uri> enlaces;

  /// `owner` con Firebase Emulator; `null` en producción.
  final String? tokenEmulador;

  /// JSON de la cuenta de servicio de Firebase (solo en producción).
  final String? cuentaDeServicio;

  /// Fecha fija para pruebas; `null` = hoy.
  final Fecha? hoy;

  static const _conValor = {'env-file', 'emulador', 'proyecto', 'hoy'};

  static Map<String, String> _opciones(List<String> argumentos) {
    final opciones = <String, String>{};
    for (var i = 0; i < argumentos.length; i++) {
      final nombre = argumentos[i].startsWith('--') ? argumentos[i].substring(2) : null;
      if (nombre == null || !_conValor.contains(nombre) || i + 1 >= argumentos.length) {
        throw FormatException('Argumento no válido: ${argumentos[i]}');
      }
      opciones[nombre] = argumentos[++i];
    }
    return opciones;
  }

  /// `CLAVE=valor` por línea; ignora líneas vacías y comentarios; quita comillas.
  static Map<String, String> _leerEnv(String texto) => {
    for (final linea in texto.split(RegExp(r'\r?\n')).map((l) => l.trim()))
      if (linea.isNotEmpty && !linea.startsWith('#') && linea.contains('='))
        linea.substring(0, linea.indexOf('=')).trim(): _sinComillas(linea.substring(linea.indexOf('=') + 1).trim()),
  };

  static String _sinComillas(String valor) =>
      valor.length >= 2 &&
          (valor.startsWith('"') && valor.endsWith('"') || valor.startsWith("'") && valor.endsWith("'"))
      ? valor.substring(1, valor.length - 1)
      : valor;
}
