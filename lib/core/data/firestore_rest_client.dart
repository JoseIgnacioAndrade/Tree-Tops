import 'dart:async';
import 'dart:convert';

import 'package:equatable/equatable.dart';
import 'package:http/http.dart' as http;

import '../domain/fallos.dart';
import '../domain/result.dart';

/// Una escritura de un `commit` de Firestore.
sealed class Escritura extends Equatable {
  const Escritura(this.ruta, this.campos, {this.marcasDeTiempoDelServidor = const []});

  /// Ruta del documento, por ejemplo `reservas/<id>`.
  final String ruta;

  /// Campos `String`, `int` o `bool`.
  final Map<String, Object> campos;

  /// Campos que reciben la hora del servidor (`REQUEST_TIME`).
  final List<String> marcasDeTiempoDelServidor;

  @override
  List<Object?> get props => [ruta, campos, marcasDeTiempoDelServidor];
}

/// Crea el documento **solo si no existe** (precondición `exists: false`).
final class CrearDocumento extends Escritura {
  const CrearDocumento(super.ruta, super.campos, {super.marcasDeTiempoDelServidor});
}

/// Cambia **solo** [campos] de un documento que **ya existe** (`updateMask` y
/// precondición `exists: true`).
final class ActualizarCampos extends Escritura {
  const ActualizarCampos(super.ruta, super.campos, {super.marcasDeTiempoDelServidor});
}

/// Borra el documento (si no existe, no pasa nada). Lo usa la sincronización
/// con Airbnb (spec 007) con permisos de administrador: las reglas no dejan
/// borrar a nadie desde el sitio.
final class EliminarDocumento extends Escritura {
  const EliminarDocumento(String ruta) : super(ruta, const {});
}

/// Cliente mínimo de la API REST de Cloud Firestore (v1).
///
/// Funciona igual contra Firebase Emulator y contra producción: solo cambia
/// [urlBase]. Convierte los errores de red y los *timeouts* en [Fallo]s para
/// que las capas de arriba nunca reciban excepciones (ver docs/arquitectura.md).
///
/// Con `token` (el `idToken` de Firebase Auth) la petición va autenticada y
/// las reglas la evalúan como esa cuenta (spec 005). Errores comunes:
/// `401` → [SesionExpirada]; sin red o sin respuesta a tiempo → [SinConexion];
/// otro código o formato → [ErrorInesperado].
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
  Future<Result<Map<String, Map<String, Object?>>>> batchGet(List<String> rutas, {String? token}) async {
    if (rutas.isEmpty) return const Exito({});

    final respuesta = await _post('batchGet', {
      'documents': [for (final ruta in rutas) '$_documentos/$ruta'],
    }, token);
    return _leerLista(respuesta, 'batchGet', (elemento) => elemento['found']);
  }

  /// Documentos de [coleccion] cuyo [campo] es igual a [valor] (`runQuery`).
  ///
  /// Un filtro de igualdad no necesita un índice compuesto. Devuelve ruta → campos.
  Future<Result<Map<String, Map<String, Object?>>>> consultar(
    String coleccion,
    String campo,
    String valor, {
    String? token,
  }) async {
    final respuesta = await _post('runQuery', {
      'structuredQuery': {
        'from': [
          {'collectionId': coleccion},
        ],
        'where': {
          'fieldFilter': {
            'field': {'fieldPath': campo},
            'op': 'EQUAL',
            'value': {'stringValue': valor},
          },
        },
      },
    }, token);
    return _leerLista(respuesta, 'runQuery', (elemento) => elemento['document']);
  }

  /// Aplica todas las [escrituras] en **un solo commit atómico**: o se aplican
  /// todas o ninguna. Si falla una precondición → [PrecondicionFallida].
  Future<Result<void>> commit(List<Escritura> escrituras, {String? token}) async {
    final respuesta = await _post('commit', {
      'writes': [for (final escritura in escrituras) _escritura(escritura)],
    }, token);
    return switch (respuesta) {
      Fallo(:final error) => Fallo(error),
      Exito(valor: final r) when r.statusCode == 200 => const Exito(null),
      Exito(valor: final r) => switch (_estadoDeError(r)) {
        'ALREADY_EXISTS' || 'FAILED_PRECONDITION' => const Fallo(PrecondicionFallida()),
        final estado => Fallo(_falloHttp(r, 'commit', estado)),
      },
    };
  }

  /// Crea el documento [ruta] **solo si no existe**.
  ///
  /// Si el documento ya existía (por ejemplo en un doble envío) también es
  /// [Exito]: la operación es idempotente (spec 004).
  Future<Result<void>> crearDocumento(
    String ruta,
    Map<String, Object> campos, {
    List<String> marcasDeTiempoDelServidor = const [],
  }) async => switch (await commit([
    CrearDocumento(ruta, campos, marcasDeTiempoDelServidor: marcasDeTiempoDelServidor),
  ])) {
    Fallo(error: PrecondicionFallida()) => const Exito(null),
    final resultado => resultado,
  };

  Map<String, Object> _escritura(Escritura escritura) => escritura is EliminarDocumento
      ? {'delete': '$_documentos/${escritura.ruta}'}
      : {
          'update': {
            'name': '$_documentos/${escritura.ruta}',
            'fields': {for (final MapEntry(:key, :value) in escritura.campos.entries) key: _aValor(value)},
          },
          if (escritura is ActualizarCampos) 'updateMask': {'fieldPaths': escritura.campos.keys.toList()},
          if (escritura.marcasDeTiempoDelServidor.isNotEmpty)
            'updateTransforms': [
              for (final campo in escritura.marcasDeTiempoDelServidor)
                {'fieldPath': campo, 'setToServerValue': 'REQUEST_TIME'},
            ],
          'currentDocument': {'exists': escritura is ActualizarCampos},
        };

  /// POST a `documents:<operacion>`. Solo falla por red; el código HTTP lo revisa quien llama.
  Future<Result<http.Response>> _post(String operacion, Object cuerpo, String? token) async {
    try {
      return Exito(
        await _http
            .post(
              Uri.parse('$_urlBase/$_documentos:$operacion'),
              headers: {'content-type': 'application/json', 'Authorization': ?(token == null ? null : 'Bearer $token')},
              body: jsonEncode(cuerpo),
            )
            .timeout(timeout),
      );
    } on TimeoutException {
      return const Fallo(SinConexion());
    } on http.ClientException {
      return const Fallo(SinConexion());
    }
  }

  /// Lee una respuesta que es una lista de elementos con un documento dentro
  /// (`found` en batchGet, `document` en runQuery).
  Result<Map<String, Map<String, Object?>>> _leerLista(
    Result<http.Response> respuesta,
    String operacion,
    Object? Function(Map<String, dynamic> elemento) documentoDe,
  ) {
    final http.Response r;
    switch (respuesta) {
      case Fallo(:final error):
        return Fallo(error);
      case Exito(:final valor):
        r = valor;
    }
    if (r.statusCode != 200) return Fallo(_falloHttp(r, operacion, _estadoDeError(r)));

    try {
      final cuerpo = jsonDecode(utf8.decode(r.bodyBytes));
      if (cuerpo is! List) return Fallo(ErrorInesperado('$operacion: se esperaba una lista'));
      final encontrados = <String, Map<String, Object?>>{};
      for (final elemento in cuerpo) {
        final documento = documentoDe(elemento as Map<String, dynamic>);
        if (documento is! Map<String, dynamic>) continue;
        final nombre = documento['name'] as String;
        final ruta = nombre.substring(nombre.indexOf('$_documentos/') + _documentos.length + 1);
        encontrados[ruta] = _campos(documento['fields'] as Map<String, dynamic>? ?? const {});
      }
      return Exito(encontrados);
    } on Object catch (error) {
      // Formato inesperado (TypeError, FormatException…): nunca se propaga como excepción.
      return Fallo(ErrorInesperado('$operacion: $error'));
    }
  }

  static FalloApp _falloHttp(http.Response respuesta, String operacion, String? estado) => respuesta.statusCode == 401
      ? const SesionExpirada()
      : ErrorInesperado('$operacion respondió ${respuesta.statusCode} ${estado ?? ''}');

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
    if (valor.containsKey('timestampValue')) return DateTime.parse(valor['timestampValue'] as String);
    if (valor.containsKey('nullValue')) return null;
    return valor; // Otros tipos se agregan cuando una spec los necesite.
  }
}
