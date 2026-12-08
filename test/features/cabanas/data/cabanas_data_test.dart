import 'dart:io';

import 'package:test/test.dart';
import 'package:tree_tops_web/features/cabanas/data/datasources/cabanas_local_data_source.dart';
import 'package:tree_tops_web/features/cabanas/data/models/catalogo_cabanas_model.dart';
import 'package:tree_tops_web/features/cabanas/data/repositories/cabana_repository_impl.dart';
import 'package:tree_tops_web/features/cabanas/domain/entities/precio_estadia.dart';

class _DataSourceContador extends CabanasLocalDataSource {
  _DataSourceContador() : super('test/fixtures/cabanas.json');

  int lecturas = 0;

  @override
  Future<CatalogoCabanasModel> leer() {
    lecturas++;
    return super.leer();
  }
}

void main() {
  group('CatalogoCabanasModel', () {
    test('convierte el JSON en el catálogo', () {
      final catalogo = CatalogoCabanasModel.fromJsonString(
        File('test/fixtures/cabanas.json').readAsStringSync(),
      ).aEntidad();

      expect(catalogo.seo.titulo, 'Cabañas – Prueba');
      expect(catalogo.mesesHaciaAdelante, 6);
      expect(catalogo.cabanas.map((c) => c.id), ['cabana-uno', 'cabana-dos']);
      final uno = catalogo.cabanas.first;
      expect(uno.nombre, 'Cabaña Uno');
      expect(uno.capacidad, 4);
      expect(uno.comodidades, ['Chimenea ficticia', 'Baño privado ficticio']);
      expect(uno.precio, PrecioEstadia(dolares: 100, noches: 5));
      expect(uno.estadiaMinimaNoches, 5);
      expect(uno.fotos.map((f) => f.alt), ['Foto ficticia A de la Cabaña Uno', 'Foto ficticia B de la Cabaña Uno']);
      expect(uno.metaDescripcion, 'Meta ficticia uno');
      expect(catalogo.cabanas.last.capacidad, isNull);
      expect(uno.airbnb, Uri.parse('https://airbnb.ejemplo.test/rooms/1'));
      expect(catalogo.cabanas.last.airbnb, isNull);
      expect(uno.ubicacion, 'Lugar Ficticio, Ciudad');
      expect(catalogo.cabanas.last.ubicacion, isNull);
    });

    test('el error dice qué campo falta y en qué cabaña', () {
      const json = '''
        {"seo": {"titulo": "T", "descripcion": "D"}, "mesesHaciaAdelante": 12,
         "cabanas": [{"id": "uno", "nombre": "Uno", "descripcion": "D", "capacidad": 2,
                      "comodidades": [], "precio": {"noches": 5}, "estadiaMinimaNoches": 5,
                      "fotos": [{"ruta": "/a.webp", "alt": "A"}], "metaDescripcion": "M"}]}''';

      expect(
        () => CatalogoCabanasModel.fromJsonString(json),
        throwsA(isA<FormatException>().having((e) => e.message, 'message', contains('cabanas[0].precio.dolares'))),
      );
    });
  });

  group('CabanaRepositoryImpl', () {
    test('lee el archivo una sola vez y reutiliza el resultado', () async {
      final fuente = _DataSourceContador();
      final repositorio = CabanaRepositoryImpl(fuente);

      final primero = await repositorio.obtenerCatalogo();
      final segundo = await repositorio.obtenerCatalogo();

      expect(identical(primero, segundo), isTrue);
      expect(fuente.lecturas, 1);
    });

    test('content/cabanas.json es válido y tiene las 3 cabañas con sus precios', () async {
      final catalogo = await CabanaRepositoryImpl(const CabanasLocalDataSource()).obtenerCatalogo();

      expect(
        catalogo.cabanas.map((c) => (c.id, c.nombre, c.precio.dolares, c.precio.noches, c.estadiaMinimaNoches)),
        [
          ('casa-del-arbol', 'Casa del Árbol', 405, 5, 5),
          ('casa-de-piedra', 'Casa de Piedra', 495, 5, 5),
          ('cabana-ilalo', 'Cabaña Ilaló', 350, 5, 5),
        ],
      );
      expect(catalogo.mesesHaciaAdelante, 12);
    });

    test('content/cabanas.json tiene el enlace público de Airbnb de cada cabaña, sin parámetros (spec 008)', () async {
      final catalogo = await CabanaRepositoryImpl(const CabanasLocalDataSource()).obtenerCatalogo();

      expect(
        {for (final c in catalogo.cabanas) c.id: c.airbnb.toString()},
        {
          'casa-del-arbol': 'https://www.airbnb.com.ec/rooms/49957216',
          'casa-de-piedra': 'https://www.airbnb.com.ec/rooms/812821514119464442',
          'cabana-ilalo': 'https://www.airbnb.com.ec/rooms/1790881633541459508',
        },
      );
    });

    test('content/cabanas.json: las tres cabañas están en Alangasí y /cabanas tiene descripción (spec 010)', () async {
      final catalogo = await CabanaRepositoryImpl(const CabanasLocalDataSource()).obtenerCatalogo();

      expect(catalogo.cabanas.map((c) => c.ubicacion), everyElement('Alangasí, Quito, Ecuador'));
      expect(catalogo.cabanas, hasLength(3));
      expect(catalogo.seo.descripcion, isNot('PENDIENTE'));
      expect(catalogo.seo.descripcion, contains('Alangasí'));
    });

    test('una ubicación que no es texto da un error con la ruta del campo', () {
      const json = '''
        {"seo": {"titulo": "T", "descripcion": "D"}, "mesesHaciaAdelante": 12,
         "cabanas": [{"id": "uno", "nombre": "Uno", "descripcion": "D", "capacidad": 2,
                      "comodidades": [], "precio": {"dolares": 1, "noches": 5}, "estadiaMinimaNoches": 5,
                      "fotos": [{"ruta": "/a.webp", "alt": "A"}], "metaDescripcion": "M", "ubicacion": 5}]}''';

      expect(
        () => CatalogoCabanasModel.fromJsonString(json),
        throwsA(isA<FormatException>().having((e) => e.message, 'message', contains('cabanas[0].ubicacion'))),
      );
    });

    test('un enlace de Airbnb que no es texto da un error con la ruta del campo', () {
      const json = '''
        {"seo": {"titulo": "T", "descripcion": "D"}, "mesesHaciaAdelante": 12,
         "cabanas": [{"id": "uno", "nombre": "Uno", "descripcion": "D", "capacidad": 2,
                      "comodidades": [], "precio": {"dolares": 1, "noches": 5}, "estadiaMinimaNoches": 5,
                      "fotos": [{"ruta": "/a.webp", "alt": "A"}], "metaDescripcion": "M", "airbnb": 5}]}''';

      expect(
        () => CatalogoCabanasModel.fromJsonString(json),
        throwsA(isA<FormatException>().having((e) => e.message, 'message', contains('cabanas[0].airbnb'))),
      );
    });
  });
}
