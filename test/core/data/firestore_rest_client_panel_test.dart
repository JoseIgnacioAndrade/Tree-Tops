import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:test/test.dart';
import 'package:tree_tops_web/core/data/firestore_rest_client.dart';
import 'package:tree_tops_web/core/domain/fallos.dart';
import 'package:tree_tops_web/core/domain/result.dart';

const _base = 'http://127.0.0.1:8085/v1';
const _documentos = 'projects/demo-treetops/databases/(default)/documents';

FirestoreRestClient cliente(MockClient servidor) =>
    FirestoreRestClient(servidor, urlBase: _base, proyecto: 'demo-treetops');

void main() {
  group('token de sesión', () {
    test('con token envía Authorization: Bearer; sin token, no', () async {
      final cabeceras = <Map<String, String>>[];
      final servidor = MockClient((request) async {
        cabeceras.add(request.headers);
        return http.Response('[]', 200);
      });

      await cliente(servidor).batchGet(['admins/uid'], token: 'token-ficticio');
      await cliente(servidor).batchGet(['ocupacion/x']);

      expect(cabeceras[0]['Authorization'], 'Bearer token-ficticio');
      expect(cabeceras[1], isNot(contains('Authorization')));
    });

    test('un 401 es SesionExpirada en todas las operaciones', () async {
      final servidor = MockClient((_) async => http.Response('{"error":{"status":"UNAUTHENTICATED"}}', 401));
      final c = cliente(servidor);

      expect(((await c.batchGet(['a/b'], token: 't')) as Fallo).error, isA<SesionExpirada>());
      expect(
        ((await c.consultar('reservas', 'estado', 'pendiente', token: 't')) as Fallo).error,
        isA<SesionExpirada>(),
      );
      expect(
        ((await c.commit([
                  const ActualizarCampos('a/b', {'x': 'y'}),
                ], token: 't'))
                as Fallo)
            .error,
        isA<SesionExpirada>(),
      );
    });
  });

  group('consultar', () {
    test('hace un runQuery por igualdad y devuelve ruta → campos', () async {
      late http.Request enviada;
      final servidor = MockClient((request) async {
        enviada = request;
        return http.Response(
          jsonEncode([
            {
              'document': {
                'name': '$_documentos/reservas/r1',
                'fields': {
                  'nombre': {'stringValue': 'Huésped Ficticio'},
                  'huespedes': {'integerValue': '2'},
                  'creadaEn': {'timestampValue': '2026-12-01T12:00:00Z'},
                },
              },
              'readTime': '2027-01-05T12:00:00Z',
            },
          ]),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      });

      final resultado = await cliente(servidor).consultar('reservas', 'estado', 'pendiente', token: 't');

      expect(enviada.url.toString(), '$_base/$_documentos:runQuery');
      expect(jsonDecode(enviada.body), {
        'structuredQuery': {
          'from': [
            {'collectionId': 'reservas'},
          ],
          'where': {
            'fieldFilter': {
              'field': {'fieldPath': 'estado'},
              'op': 'EQUAL',
              'value': {'stringValue': 'pendiente'},
            },
          },
        },
      });
      expect((resultado as Exito<Map<String, Map<String, Object?>>>).valor, {
        'reservas/r1': {'nombre': 'Huésped Ficticio', 'huespedes': 2, 'creadaEn': DateTime.utc(2026, 12, 1, 12)},
      });
    });

    test('sin resultados (solo readTime) devuelve un mapa vacío', () async {
      final servidor = MockClient((_) async => http.Response('[{"readTime":"2027-01-05T12:00:00Z"}]', 200));

      final resultado = await cliente(servidor).consultar('reservas', 'estado', 'rechazada');

      expect((resultado as Exito<Map<String, Map<String, Object?>>>).valor, isEmpty);
    });
  });

  group('commit', () {
    test('envía crear (exists=false) y actualizar (updateMask, exists=true) en un solo commit', () async {
      late http.Request enviada;
      final servidor = MockClient((request) async {
        enviada = request;
        return http.Response('{"writeResults":[{},{}]}', 200);
      });

      final resultado = await cliente(servidor).commit([
        const ActualizarCampos('reservas/r1', {'estado': 'aprobada'}, marcasDeTiempoDelServidor: ['decididaEn']),
        const CrearDocumento('ocupacion/casa_2027-01-20', {'fecha': '2027-01-20'}),
      ], token: 't');

      expect(resultado, isA<Exito<void>>());
      expect(enviada.url.toString(), '$_base/$_documentos:commit');
      expect(jsonDecode(enviada.body), {
        'writes': [
          {
            'update': {
              'name': '$_documentos/reservas/r1',
              'fields': {
                'estado': {'stringValue': 'aprobada'},
              },
            },
            'updateMask': {
              'fieldPaths': ['estado'],
            },
            'updateTransforms': [
              {'fieldPath': 'decididaEn', 'setToServerValue': 'REQUEST_TIME'},
            ],
            'currentDocument': {'exists': true},
          },
          {
            'update': {
              'name': '$_documentos/ocupacion/casa_2027-01-20',
              'fields': {
                'fecha': {'stringValue': '2027-01-20'},
              },
            },
            'currentDocument': {'exists': false},
          },
        ],
      });
    });

    test('si falla una precondición es PrecondicionFallida', () async {
      for (final (codigo, estado) in [(409, 'ALREADY_EXISTS'), (400, 'FAILED_PRECONDITION')]) {
        final servidor = MockClient(
          (_) async => http.Response(
            jsonEncode({
              'error': {'code': codigo, 'status': estado},
            }),
            codigo,
          ),
        );
        final resultado = await cliente(servidor).commit([const CrearDocumento('a/b', {})]);
        expect((resultado as Fallo).error, isA<PrecondicionFallida>(), reason: estado);
      }
    });

    test('un 403 (las reglas lo rechazan) es ErrorInesperado', () async {
      final servidor = MockClient((_) async => http.Response('{"error":{"status":"PERMISSION_DENIED"}}', 403));

      final resultado = await cliente(servidor).commit([const CrearDocumento('a/b', {})], token: 't');

      expect((resultado as Fallo).error, isA<ErrorInesperado>());
    });
  });
}
