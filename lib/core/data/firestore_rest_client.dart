import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../domain/fallos.dart';
import '../domain/result.dart';

/// Cliente mínimo de la API REST de Cloud Firestore (v1).
///
/// Funciona igual contra Firebase Emulator y contra producción: solo cambia
/// [urlBase]. Convierte los errores de red y los *timeouts* en [Fallo]s para
/// que las capas de arriba nunca reciban excepciones (ver docs/arquitectura.md).
class FirestoreRestClient {
  FirestoreRestClient(
    this._http, {
    required String urlBase,
    required String proyecto,
    this.timeout = const Duration(seconds: 10),
  }) : _documentos = 'projects/$proyecto/databases/(default)/documents',
       _urlBase = urlBase.endsWith('/') ? urlBase.substring(0, urlBase.length - 1) : urlBase;

  final http.Client _http;
  final String _urlBase;
  final String _documentos;
  final Duration timeout;

  /// Lee varios documentos por su ruta (por ejemplo `ocupacion/<id>`).
  ///
  /// Devuelve solo los que existen: ruta → campos (`stringValue` → `String`, etc.).
  Future<Result<Map<String, Map<String, Object?>>>> batchGet(List<String> rutas) async {
    if (rutas.isEmpty) return const Exito({});

    final http.Response respuesta;
    try {
      respuesta = await _http
          .post(
            Uri.parse('$_urlBase/$_documentos:batchGet'),
            headers: {'content-type': 'application/json'},
            body: jsonEncode({
              'documents': [for (final ruta in rutas) '$_documentos/$ruta'],
            }),
          )
          .timeout(timeout);
    } on TimeoutException {
      return const Fallo(SinConexion());
    } on http.ClientException {
      return const Fallo(SinConexion());
    }

    if (respuesta.statusCode != 200) {
      return Fallo(ErrorInesperado('batchGet respondió ${respuesta.statusCode}'));
    }

    try {
      final cuerpo = jsonDecode(utf8.decode(respuesta.bodyBytes));
      if (cuerpo is! List) return const Fallo(ErrorInesperado('batchGet: se esperaba una lista'));
      final encontrados = <String, Map<String, Object?>>{};
      for (final elemento in cuerpo) {
        final documento = (elemento as Map<String, dynamic>)['found'];
        if (documento is! Map<String, dynamic>) continue;
        final nombre = documento['name'] as String;
        final ruta = nombre.substring(nombre.indexOf('$_documentos/') + _documentos.length + 1);
        encontrados[ruta] = _campos(documento['fields'] as Map<String, dynamic>? ?? const {});
      }
      return Exito(encontrados);
    } on Object catch (error) {
      // Formato inesperado (TypeError, FormatException…): nunca se propaga como excepción.
      return Fallo(ErrorInesperado('batchGet: $error'));
    }
  }

  /// Crea el documento [ruta] con [campos] (`String`, `int` o `bool`) **solo si no
  /// existe** (precondición `exists: false`). Los campos de
  /// [marcasDeTiempoDelServidor] reciben la hora del servidor (`REQUEST_TIME`).
  ///
  /// Si el documento ya existía (`ALREADY_EXISTS` o `FAILED_PRECONDITION`, por
  /// ejemplo en un doble envío) también es [Exito]: la operación es idempotente.
  Future<Result<void>> crearDocumento(
    String ruta,
    Map<String, Object> campos, {
    List<String> marcasDeTiempoDelServidor = const [],
  }) async {
    final http.Response respuesta;
    try {
      respuesta = await _http
          .post(
            Uri.parse('$_urlBase/$_documentos:commit'),
            headers: {'content-type': 'application/json'},
            body: jsonEncode({
              'writes': [
                {
                  'update': {
                    'name': '$_documentos/$ruta',
                    'fields': {for (final MapEntry(:key, :value) in campos.entries) key: _aValor(value)},
                  },
                  if (marcasDeTiempoDelServidor.isNotEmpty)
                    'updateTransforms': [
                      for (final campo in marcasDeTiempoDelServidor)
                        {'fieldPath': campo, 'setToServerValue': 'REQUEST_TIME'},
                    ],
                  'currentDocument': {'exists': false},
                },
              ],
            }),
          )
          .timeout(timeout);
    } on TimeoutException {
      return const Fallo(SinConexion());
    } on http.ClientException {
      return const Fallo(SinConexion());
    }

    if (respuesta.statusCode == 200) return const Exito(null);
    final estado = _estadoDeError(respuesta);
    if (estado == 'ALREADY_EXISTS' || estado == 'FAILED_PRECONDITION') return const Exito(null);
    return Fallo(ErrorInesperado('commit respondió ${respuesta.statusCode} $estado'));
  }

  static String? _estadoDeError(http.Response respuesta) {
    try {
      final cuerpo = jsonDecode(utf8.decode(respuesta.bodyBytes));
      return ((cuerpo as Map<String, dynamic>)['error'] as Map<String, dynamic>)['status'] as String?;
    } on Object {
      return null;
    }
  }

  static Map<String, Object> _aValor(Object valor) => switch (valor) {
    final String texto => {'stringValue': texto},
    final int entero => {'integerValue': '$entero'},
    final bool logico => {'booleanValue': logico},
    _ => throw ArgumentError.value(valor, 'valor', 'Tipo no soportado'),
  };

  static Map<String, Object?> _campos(Map<String, dynamic> campos) => {
    for (final MapEntry(:key, :value) in campos.entries) key: _valor(value as Map<String, dynamic>),
  };

  static Object? _valor(Map<String, dynamic> valor) {
    if (valor.containsKey('stringValue')) return valor['stringValue'] as String;
    if (valor.containsKey('integerValue')) return int.parse(valor['integerValue'] as String);
    if (valor.containsKey('booleanValue')) return valor['booleanValue'] as bool;
    if (valor.containsKey('nullValue')) return null;
    return valor; // Otros tipos se agregan cuando una spec los necesite.
  }
}
