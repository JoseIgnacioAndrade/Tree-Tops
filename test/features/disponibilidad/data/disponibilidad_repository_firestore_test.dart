import 'package:mocktail/mocktail.dart';
import 'package:test/test.dart';
import 'package:tree_tops_web/core/data/firestore_rest_client.dart';
import 'package:tree_tops_web/core/domain/fallos.dart';
import 'package:tree_tops_web/core/domain/fecha.dart';
import 'package:tree_tops_web/core/domain/mes.dart';
import 'package:tree_tops_web/core/domain/result.dart';
import 'package:tree_tops_web/features/disponibilidad/data/disponibilidad_repository_firestore.dart';

class _ClienteMock extends Mock implements FirestoreRestClient {}

void main() {
  late _ClienteMock cliente;

  setUp(() => cliente = _ClienteMock());

  test('pide una ruta por cada noche del mes', () async {
    when(() => cliente.batchGet(any())).thenAnswer((_) async => const Exito({}));

    await DisponibilidadRepositoryFirestore(cliente).nochesOcupadas('casa-del-arbol', Mes(2027, 2));

    final rutas = verify(() => cliente.batchGet(captureAny())).captured.single as List<String>;
    expect(rutas.length, 28);
    expect(rutas.first, 'ocupacion/casa-del-arbol_2027-02-01');
    expect(rutas.last, 'ocupacion/casa-del-arbol_2027-02-28');
  });

  test('convierte los documentos encontrados en fechas', () async {
    when(() => cliente.batchGet(any())).thenAnswer(
      (_) async => const Exito({
        'ocupacion/casa-del-arbol_2027-01-10': {'fecha': '2027-01-10'},
        'ocupacion/casa-del-arbol_2027-01-11': {'fecha': '2027-01-11'},
      }),
    );

    final resultado = await DisponibilidadRepositoryFirestore(cliente).nochesOcupadas('casa-del-arbol', Mes(2027, 1));

    expect((resultado as Exito<Set<Fecha>>).valor, {Fecha(2027, 1, 10), Fecha(2027, 1, 11)});
  });

  test('un documento con fecha inválida es ErrorInesperado', () async {
    when(() => cliente.batchGet(any())).thenAnswer(
      (_) async => const Exito({
        'ocupacion/casa-del-arbol_2027-01-10': {'fecha': 'no-es-fecha'},
      }),
    );

    final resultado = await DisponibilidadRepositoryFirestore(cliente).nochesOcupadas('casa-del-arbol', Mes(2027, 1));

    expect((resultado as Fallo).error, isA<ErrorInesperado>());
  });

  test('propaga el fallo del cliente', () async {
    when(() => cliente.batchGet(any())).thenAnswer((_) async => const Fallo(SinConexion()));

    final resultado = await DisponibilidadRepositoryFirestore(cliente).nochesOcupadas('casa-del-arbol', Mes(2027, 1));

    expect((resultado as Fallo).error, isA<SinConexion>());
  });
}
