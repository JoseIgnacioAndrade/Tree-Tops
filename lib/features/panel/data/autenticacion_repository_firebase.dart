import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../../core/domain/fallos.dart';
import '../../../core/domain/result.dart';
import '../domain/entities/sesion_familia.dart';
import '../domain/repositories/autenticacion_repository.dart';

/// Inicio de sesión con Firebase Auth por REST (`accounts:signInWithPassword`).
///
/// Funciona igual contra el emulador de Auth y contra producción: solo cambia
/// [urlBase]. La [claveApi] web de Firebase **no es secreta** (viaja al navegador).
class AutenticacionRepositoryFirebase implements AutenticacionRepository {
  AutenticacionRepositoryFirebase(
    this._http, {
    required this.urlBase,
    required this.claveApi,
    this.timeout = const Duration(seconds: 10),
  });

  final http.Client _http;
  final String urlBase;
  final String claveApi;
  final Duration timeout;

  /// Errores que significan "correo o contraseña incorrectos". Todos dan el
  /// mismo fallo para no revelar si el correo existe (criterio 2).
  static const _credencialesInvalidas = {
    'EMAIL_NOT_FOUND',
    'INVALID_PASSWORD',
    'INVALID_LOGIN_CREDENTIALS',
    'INVALID_EMAIL',
    'USER_DISABLED',
  };

  @override
  Future<Result<SesionFamilia>> iniciarSesion(String correo, String contrasena) async {
    final http.Response respuesta;
    try {
      respuesta = await _http
          .post(
            Uri.parse('$urlBase/accounts:signInWithPassword?key=$claveApi'),
            headers: {'content-type': 'application/json'},
            body: jsonEncode({'email': correo, 'password': contrasena, 'returnSecureToken': true}),
          )
          .timeout(timeout);
    } on TimeoutException {
      return const Fallo(SinConexion());
    } on http.ClientException {
      return const Fallo(SinConexion());
    }

    try {
      final cuerpo = jsonDecode(utf8.decode(respuesta.bodyBytes)) as Map<String, dynamic>;
      if (respuesta.statusCode == 200) {
        return Exito(SesionFamilia(uid: cuerpo['localId'] as String, token: cuerpo['idToken'] as String));
      }
      // El mensaje puede traer un detalle: "TOO_MANY_ATTEMPTS_TRY_LATER : …".
      final codigo = ((cuerpo['error'] as Map<String, dynamic>)['message'] as String).split(' ').first;
      if (_credencialesInvalidas.contains(codigo)) return const Fallo(CredencialesInvalidas());
      if (codigo == 'TOO_MANY_ATTEMPTS_TRY_LATER') return const Fallo(DemasiadosIntentos());
      return Fallo(ErrorInesperado('signInWithPassword: $codigo'));
    } on Object catch (error) {
      return Fallo(ErrorInesperado('signInWithPassword respondió ${respuesta.statusCode}: $error'));
    }
  }
}
