import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:test/test.dart';
import 'package:tree_tops_web/core/domain/fallos.dart';
import 'package:tree_tops_web/core/domain/result.dart';
import 'package:tree_tops_web/features/panel/data/autenticacion_repository_firebase.dart';
import 'package:tree_tops_web/features/panel/domain/entities/sesion_familia.dart';

const _url = 'http://127.0.0.1:9099/identitytoolkit.googleapis.com/v1';

AutenticacionRepositoryFirebase repositorio(MockClient servidor, {Duration timeout = const Duration(seconds: 10)}) =>
    AutenticacionRepositoryFirebase(servidor, urlBase: _url, claveApi: 'demo-api-key', timeout: timeout);

MockClient errorDeAuth(String mensaje) => MockClient(
  (_) async => http.Response(
    jsonEncode({
      'error': {'code': 400, 'message': mensaje},
    }),
    400,
  ),
);

void main() {
  test('inicia sesión con correo y contraseña y devuelve uid y token', () async {
    late http.Request enviada;
    final servidor = MockClient((request) async {
      enviada = request;
      return http.Response(jsonEncode({'localId': 'uid-ficticio', 'idToken': 'token-ficticio'}), 200);
    });

    final resultado = await repositorio(servidor).iniciarSesion('familia@ejemplo.test', 'clave-ficticia');

    expect(
      (resultado as Exito<SesionFamilia>).valor,
      const SesionFamilia(uid: 'uid-ficticio', token: 'token-ficticio'),
    );
    expect(enviada.method, 'POST');
    expect(enviada.url.toString(), '$_url/accounts:signInWithPassword?key=demo-api-key');
    expect(jsonDecode(enviada.body), {
      'email': 'familia@ejemplo.test',
      'password': 'clave-ficticia',
      'returnSecureToken': true,
    });
  });

  test('cualquier error de correo o contraseña es CredencialesInvalidas (sin decir cuál)', () async {
    for (final mensaje in [
      'EMAIL_NOT_FOUND',
      'INVALID_PASSWORD',
      'INVALID_LOGIN_CREDENTIALS',
      'INVALID_EMAIL',
      'USER_DISABLED',
    ]) {
      final resultado = await repositorio(errorDeAuth(mensaje)).iniciarSesion('a@ejemplo.test', 'x');
      expect((resultado as Fallo).error, isA<CredencialesInvalidas>(), reason: mensaje);
    }
  });

  test('demasiados intentos tiene su propio fallo', () async {
    final resultado = await repositorio(
      errorDeAuth('TOO_MANY_ATTEMPTS_TRY_LATER : Access to this account has been temporarily disabled'),
    ).iniciarSesion('a@ejemplo.test', 'x');

    expect((resultado as Fallo).error, isA<DemasiadosIntentos>());
  });

  test('otros errores son ErrorInesperado; sin red o sin respuesta es SinConexion', () async {
    expect(
      ((await repositorio(errorDeAuth('API_KEY_INVALID')).iniciarSesion('a@ejemplo.test', 'x')) as Fallo).error,
      isA<ErrorInesperado>(),
    );
    expect(
      ((await repositorio(MockClient((_) async => http.Response('no es json', 500))).iniciarSesion('a', 'x')) as Fallo)
          .error,
      isA<ErrorInesperado>(),
    );
    final sinRed = MockClient((_) async => throw http.ClientException('sin red'));
    expect(((await repositorio(sinRed).iniciarSesion('a', 'x')) as Fallo).error, isA<SinConexion>());
    final lento = MockClient((_) => Completer<http.Response>().future);
    expect(
      ((await repositorio(lento, timeout: const Duration(milliseconds: 10)).iniciarSesion('a', 'x')) as Fallo).error,
      isA<SinConexion>(),
    );
  });
}
