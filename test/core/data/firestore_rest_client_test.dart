import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:test/test.dart';
import 'package:tree_tops_web/core/data/firestore_rest_client.dart';
import 'package:tree_tops_web/core/domain/fallos.dart';
import 'package:tree_tops_web/core/domain/result.dart';

const _base = 'http://127.0.0.1:8085/v1';
const _proyecto = 'demo-treetops';
const _documentos = 'projects/$_proyecto/databases/(default)/documents';

FirestoreRestClient cliente(MockClient servidor, {Duration timeout = const Duration(seconds: 10)}) =>
    FirestoreRestClient(servidor, urlBase: _base, proyecto: _proyecto, timeout: timeout);

void main() {
  test('batchGet envía las rutas completas y devuelve los documentos encontrados', () async {
    late http.Request enviada;
    final servidor = MockClient((request) async {
      enviada = request;
      return http.Response(
        jsonEncode([
          {
            'found': {
              'name': '$_documentos/ocupacion/casa-del-arbol_2027-01-10',
              'fields': {
                'fecha': {'stringValue': '2027-01-10'},
                'cabanaId': {'stringValue': 'casa-del-arbol'},
              },
            },
            'readTime': '2027-01-05T12:00:00Z',
          },
          {'missing': '$_documentos/ocupacion/casa-del-arbol_2027-01-11', 'readTime': '2027-01-05T12:00:00Z'},
        ]),
        200,
        headers: {'content-type': 'application/json; charset=utf-8'},
      );
    });

    final resultado = await cliente(
      servidor,
    ).batchGet(['ocupacion/casa-del-arbol_2027-01-10', 'ocupacion/casa-del-arbol_2027-01-11']);

    expect(enviada.method, 'POST');
    expect(enviada.url.toString(), '$_base/$_documentos:batchGet');
    expect(jsonDecode(enviada.body), {
      'documents': [
        '$_documentos/ocupacion/casa-del-arbol_2027-01-10',
        '$_documentos/ocupacion/casa-del-arbol_2027-01-11',
      ],
    });
    final documentos = (resultado as Exito<Map<String, Map<String, Object?>>>).valor;
    expect(documentos.keys, ['ocupacion/casa-del-arbol_2027-01-10']);
    expect(documentos['ocupacion/casa-del-arbol_2027-01-10'], {'fecha': '2027-01-10', 'cabanaId': 'casa-del-arbol'});
  });

  test('una lista vacía no hace ninguna petición', () async {
    var peticiones = 0;
    final servidor = MockClient((_) async {
      peticiones++;
      return http.Response('[]', 200);
    });

    final resultado = await cliente(servidor).batchGet([]);

    expect((resultado as Exito).valor, isEmpty);
    expect(peticiones, 0);
  });

  test('un error del servidor es ErrorInesperado', () async {
    final servidor = MockClient((_) async => http.Response('{"error": "interno"}', 500));

    final resultado = await cliente(servidor).batchGet(['ocupacion/x']);

    expect((resultado as Fallo).error, isA<ErrorInesperado>());
  });

  test('un error de red es SinConexion', () async {
    final servidor = MockClient((_) async => throw http.ClientException('sin red'));

    final resultado = await cliente(servidor).batchGet(['ocupacion/x']);

    expect((resultado as Fallo).error, isA<SinConexion>());
  });

  test('si la respuesta tarda más que el timeout es SinConexion', () async {
    final servidor = MockClient((_) => Completer<http.Response>().future);

    final resultado = await cliente(servidor, timeout: const Duration(milliseconds: 20)).batchGet(['ocupacion/x']);

    expect((resultado as Fallo).error, isA<SinConexion>());
  });

  test('una respuesta con formato desconocido es ErrorInesperado', () async {
    final servidor = MockClient((_) async => http.Response('{"no": "es una lista"}', 200));

    final resultado = await cliente(servidor).batchGet(['ocupacion/x']);

    expect((resultado as Fallo).error, isA<ErrorInesperado>());
  });
}
