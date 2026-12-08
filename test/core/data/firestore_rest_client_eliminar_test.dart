import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:test/test.dart';
import 'package:tree_tops_web/core/data/firestore_rest_client.dart';
import 'package:tree_tops_web/core/domain/result.dart';

const _documentos = 'projects/demo-treetops/databases/(default)/documents';

void main() {
  test('EliminarDocumento se envía como delete en el mismo commit que las creaciones', () async {
    late Map<String, dynamic> cuerpo;
    final servidor = MockClient((request) async {
      cuerpo = jsonDecode(request.body) as Map<String, dynamic>;
      return http.Response('{}', 200);
    });
    final cliente = FirestoreRestClient(servidor, urlBase: 'http://127.0.0.1:8085/v1', proyecto: 'demo-treetops');

    final resultado = await cliente.commit([
      const CrearDocumento('ocupacion/a_2027-01-20', {'fecha': '2027-01-20'}),
      const EliminarDocumento('ocupacion/a_2027-01-21'),
    ], token: 'owner');

    expect(resultado, isA<Exito<void>>());
    final escrituras = cuerpo['writes'] as List;
    expect(escrituras[1], {'delete': '$_documentos/ocupacion/a_2027-01-21'});
    expect((escrituras[0] as Map)['currentDocument'], {'exists': false});
  });
}
