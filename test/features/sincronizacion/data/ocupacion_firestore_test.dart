import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:test/test.dart';
import 'package:tree_tops_web/core/data/firestore_rest_client.dart';
import 'package:tree_tops_web/core/domain/fecha.dart';
import 'package:tree_tops_web/core/domain/result.dart';
import 'package:tree_tops_web/features/sincronizacion/data/ocupacion_firestore.dart';
import 'package:tree_tops_web/features/sincronizacion/domain/entities/origen_noche.dart';

const _documentos = 'projects/demo-treetops/databases/(default)/documents';

Map<String, Object> documento(String id, Map<String, String> campos) => {
  'document': {
    'name': '$_documentos/ocupacion/$id',
    'fields': {
      for (final MapEntry(:key, :value) in campos.entries) key: {'stringValue': value},
    },
  },
};

void main() {
  final pedidos = <http.Request>[];
  late String respuesta;

  OcupacionFirestore repositorio() {
    final servidor = MockClient((request) async {
      pedidos.add(request);
      return http.Response(respuesta, 200);
    });
    return OcupacionFirestore(
      FirestoreRestClient(servidor, urlBase: 'http://127.0.0.1:8085/v1', proyecto: 'demo-treetops'),
      token: 'owner',
    );
  }

  setUp(pedidos.clear);

  test('noches: consulta las de la cabaña y distingue web de Airbnb', () async {
    respuesta = jsonEncode([
      documento('casa-del-arbol_2027-01-10', {
        'cabanaId': 'casa-del-arbol',
        'fecha': '2027-01-10',
        'reservaId': 'reserva-ficticia-1',
      }),
      documento('casa-del-arbol_2027-01-20', {'cabanaId': 'casa-del-arbol', 'fecha': '2027-01-20', 'origen': 'airbnb'}),
    ]);

    final resultado = await repositorio().noches('casa-del-arbol');

    expect((resultado as Exito).valor, {
      Fecha.parse('2027-01-10'): OrigenNoche.web,
      Fecha.parse('2027-01-20'): OrigenNoche.airbnb,
    });
    final consulta = jsonDecode(pedidos.single.body) as Map<String, dynamic>;
    expect(pedidos.single.url.path, endsWith(':runQuery'));
    expect(jsonEncode(consulta), contains('"collectionId":"ocupacion"'));
    expect(jsonEncode(consulta), contains('"stringValue":"casa-del-arbol"'));
    expect(pedidos.single.headers['Authorization'], 'Bearer owner');
  });

  test('aplicar: crea solo con cabaña, fecha y origen, y borra en el mismo commit', () async {
    respuesta = '{}';

    final resultado = await repositorio().aplicar(
      'cabana-ilalo',
      agregar: {Fecha.parse('2027-01-20')},
      quitar: {Fecha.parse('2027-01-25')},
    );

    expect(resultado, isA<Exito<void>>());
    final escrituras = (jsonDecode(pedidos.single.body) as Map<String, dynamic>)['writes'] as List;
    expect(escrituras, [
      {
        'update': {
          'name': '$_documentos/ocupacion/cabana-ilalo_2027-01-20',
          'fields': {
            'cabanaId': {'stringValue': 'cabana-ilalo'},
            'fecha': {'stringValue': '2027-01-20'},
            'origen': {'stringValue': 'airbnb'},
          },
        },
        'currentDocument': {'exists': false},
      },
      {'delete': '$_documentos/ocupacion/cabana-ilalo_2027-01-25'},
    ]);
  });

  test('aplicar: más de 400 escrituras van en varios commits', () async {
    respuesta = '{}';
    var dia = Fecha.parse('2027-01-01');
    final muchas = <Fecha>{};
    for (var i = 0; i < 450; i++) {
      muchas.add(dia);
      dia = dia.siguiente();
    }

    await repositorio().aplicar('cabana-ilalo', agregar: muchas, quitar: {});

    expect(pedidos, hasLength(2));
  });

  test('aplicar sin cambios no hace pedidos', () async {
    await repositorio().aplicar('cabana-ilalo', agregar: {}, quitar: {});
    expect(pedidos, isEmpty);
  });
}
