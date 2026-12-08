import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:test/test.dart';
import 'package:tree_tops_web/core/data/firestore_rest_client.dart';
import 'package:tree_tops_web/core/domain/fallos.dart';
import 'package:tree_tops_web/core/domain/result.dart';

const _base = 'http://127.0.0.1:8085/v1';
const _documentos = 'projects/demo-treetops/databases/(default)/documents';

FirestoreRestClient cliente(MockClient servidor, {Duration timeout = const Duration(seconds: 10)}) =>
    FirestoreRestClient(servidor, urlBase: _base, proyecto: 'demo-treetops', timeout: timeout);

MockClient responde(int estado, [Object cuerpo = const {}]) =>
    MockClient((_) async => http.Response(jsonEncode(cuerpo), estado));

Future<Result<void>> crear(MockClient servidor) =>
    cliente(servidor).crearDocumento('reservas/abc', {'nombre': 'Ficticio'});

void main() {
  test('crearDocumento hace un commit con precondición y fecha del servidor', () async {
    late http.Request enviada;
    final servidor = MockClient((request) async {
      enviada = request;
      return http.Response('{"writeResults":[{}]}', 200);
    });

    final resultado = await cliente(servidor).crearDocumento(
      'reservas/abc',
      {'nombre': 'Huésped Ficticio', 'huespedes': 2, 'activo': true},
      marcasDeTiempoDelServidor: ['creadaEn'],
    );

    expect(resultado, isA<Exito<void>>());
    expect(enviada.method, 'POST');
    expect(enviada.url.toString(), '$_base/$_documentos:commit');
    expect(jsonDecode(utf8.decode(enviada.bodyBytes)), {
      'writes': [
        {
          'update': {
            'name': '$_documentos/reservas/abc',
            'fields': {
              'nombre': {'stringValue': 'Huésped Ficticio'},
              'huespedes': {'integerValue': '2'},
              'activo': {'booleanValue': true},
            },
          },
          'updateTransforms': [
            {'fieldPath': 'creadaEn', 'setToServerValue': 'REQUEST_TIME'},
          ],
          'currentDocument': {'exists': false},
        },
      ],
    });
  });

  test('si el documento ya existe (doble envío) también es Exito', () async {
    final yaExiste = {
      'error': {'code': 409, 'status': 'ALREADY_EXISTS'},
    };
    final precondicion = {
      'error': {'code': 400, 'status': 'FAILED_PRECONDITION'},
    };
    expect(await crear(responde(409, yaExiste)), isA<Exito<void>>());
    expect(await crear(responde(400, precondicion)), isA<Exito<void>>());
  });

  test('si las reglas lo rechazan es ErrorInesperado', () async {
    final resultado = await crear(
      responde(403, {
        'error': {'code': 403, 'status': 'PERMISSION_DENIED'},
      }),
    );
    expect((resultado as Fallo).error, isA<ErrorInesperado>());
  });

  test('un error del servidor es ErrorInesperado', () async {
    expect(((await crear(responde(500))) as Fallo).error, isA<ErrorInesperado>());
    expect(
      ((await crear(MockClient((_) async => http.Response('no es json', 400)))) as Fallo).error,
      isA<ErrorInesperado>(),
    );
  });

  test('sin red o sin respuesta a tiempo es SinConexion', () async {
    final sinRed = MockClient((_) async => throw http.ClientException('sin red'));
    expect(((await crear(sinRed)) as Fallo).error, isA<SinConexion>());

    final lento = MockClient((_) => Completer<http.Response>().future);
    final resultado = await cliente(
      lento,
      timeout: const Duration(milliseconds: 10),
    ).crearDocumento('reservas/abc', {});
    expect((resultado as Fallo).error, isA<SinConexion>());
  });
}
