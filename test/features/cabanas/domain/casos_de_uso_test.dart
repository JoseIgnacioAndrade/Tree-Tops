import 'package:mocktail/mocktail.dart';
import 'package:test/test.dart';
import 'package:tree_tops_web/core/domain/seo.dart';
import 'package:tree_tops_web/features/cabanas/domain/entities/catalogo_cabanas.dart';
import 'package:tree_tops_web/features/cabanas/domain/repositories/cabana_repository.dart';
import 'package:tree_tops_web/features/cabanas/domain/usecases/obtener_cabana.dart';
import 'package:tree_tops_web/features/cabanas/domain/usecases/obtener_catalogo_cabanas.dart';

import 'entidades_test.dart' show cabanaDePrueba;

class _CabanaRepositoryMock extends Mock implements CabanaRepository {}

void main() {
  late _CabanaRepositoryMock repositorio;
  final catalogo = CatalogoCabanas(
    cabanas: [
      cabanaDePrueba(id: 'uno'),
      cabanaDePrueba(id: 'dos'),
    ],
    seo: const Seo(titulo: 'Cabañas', descripcion: 'Descripción'),
  );

  setUp(() {
    repositorio = _CabanaRepositoryMock();
    when(repositorio.obtenerCatalogo).thenAnswer((_) async => catalogo);
  });

  test('ObtenerCatalogoCabanas devuelve el catálogo del repositorio', () async {
    expect(await ObtenerCatalogoCabanas(repositorio)(), catalogo);
    verify(repositorio.obtenerCatalogo).called(1);
  });

  test('ObtenerCabana devuelve la cabaña con ese id', () async {
    expect((await ObtenerCabana(repositorio)('dos'))?.id, 'dos');
  });

  test('ObtenerCabana devuelve null si el id no existe', () async {
    expect(await ObtenerCabana(repositorio)('no-existe'), isNull);
  });
}
