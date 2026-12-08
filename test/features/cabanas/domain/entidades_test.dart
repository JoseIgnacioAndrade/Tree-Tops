import 'package:test/test.dart';
import 'package:tree_tops_web/core/domain/imagen.dart';
import 'package:tree_tops_web/core/domain/seo.dart';
import 'package:tree_tops_web/features/cabanas/domain/entities/cabana.dart';
import 'package:tree_tops_web/features/cabanas/domain/entities/catalogo_cabanas.dart';
import 'package:tree_tops_web/features/cabanas/domain/entities/precio_estadia.dart';

Cabana cabanaDePrueba({
  String id = 'cabana-uno',
  List<Imagen>? fotos,
  int estadiaMinimaNoches = 5,
  Uri? airbnb,
  String? ubicacion,
}) => Cabana(
  id: id,
  nombre: 'Cabaña Uno',
  descripcion: 'Descripción ficticia',
  capacidad: 4,
  comodidades: const ['Chimenea ficticia'],
  precio: PrecioEstadia(dolares: 100, noches: 5),
  estadiaMinimaNoches: estadiaMinimaNoches,
  fotos: fotos ?? [Imagen(ruta: '/images/uno.webp', alt: 'Foto ficticia')],
  metaDescripcion: 'Meta ficticia',
  airbnb: airbnb,
  ubicacion: ubicacion,
);

void main() {
  group('PrecioEstadia', () {
    test('guarda dólares y noches', () {
      final precio = PrecioEstadia(dolares: 405, noches: 5);
      expect((precio.dolares, precio.noches), (405, 5));
    });

    test('rechaza valores cero o negativos', () {
      expect(() => PrecioEstadia(dolares: 0, noches: 5), throwsArgumentError);
      expect(() => PrecioEstadia(dolares: 405, noches: 0), throwsArgumentError);
      expect(() => PrecioEstadia(dolares: -1, noches: 5), throwsArgumentError);
    });
  });

  group('Cabana', () {
    test('acepta datos válidos y capacidad por confirmar (null)', () {
      expect(cabanaDePrueba().id, 'cabana-uno');
      expect(
        Cabana(
          id: 'x',
          nombre: 'X',
          descripcion: 'D',
          capacidad: null,
          comodidades: const [],
          precio: PrecioEstadia(dolares: 1, noches: 1),
          estadiaMinimaNoches: 1,
          fotos: [Imagen(ruta: '/a.webp', alt: 'A')],
          metaDescripcion: 'M',
        ).capacidad,
        isNull,
      );
    });

    test('rechaza un id que no es slug', () {
      for (final id in ['', 'Casa del Árbol', 'casa_arbol', '-casa', 'casa-', 'casa--arbol']) {
        expect(() => cabanaDePrueba(id: id), throwsArgumentError, reason: id);
      }
    });

    test('rechaza una cabaña sin fotos', () {
      expect(() => cabanaDePrueba(fotos: []), throwsArgumentError);
    });

    test('rechaza una estadía mínima menor que 1', () {
      expect(() => cabanaDePrueba(estadiaMinimaNoches: 0), throwsArgumentError);
    });

    test('el enlace de Airbnb es opcional y debe ser https (spec 008)', () {
      expect(cabanaDePrueba().airbnb, isNull);
      // Spec 010: la ubicación es opcional.
      expect(cabanaDePrueba().ubicacion, isNull);
      expect(cabanaDePrueba(ubicacion: 'Lugar Ficticio').ubicacion, 'Lugar Ficticio');
      final enlace = Uri.parse('https://airbnb.ejemplo.test/rooms/1');
      expect(cabanaDePrueba(airbnb: enlace).airbnb, enlace);
      expect(() => cabanaDePrueba(airbnb: Uri.parse('http://airbnb.ejemplo.test/rooms/1')), throwsArgumentError);
    });
  });

  group('CatalogoCabanas', () {
    const seo = Seo(titulo: 'Cabañas', descripcion: 'Descripción');

    test('la estadía mínima del lodge es la menor entre sus cabañas', () {
      final catalogo = CatalogoCabanas(
        cabanas: [
          cabanaDePrueba(id: 'uno', estadiaMinimaNoches: 7),
          cabanaDePrueba(id: 'dos', estadiaMinimaNoches: 5),
        ],
        seo: seo,
      );

      expect(catalogo.estadiaMinimaNoches, 5);
    });

    test('un catálogo sin cabañas no tiene estadía mínima', () {
      expect(CatalogoCabanas(cabanas: const [], seo: seo).estadiaMinimaNoches, isNull);
    });

    test('busca una cabaña por id', () {
      final catalogo = CatalogoCabanas(
        cabanas: [
          cabanaDePrueba(id: 'uno'),
          cabanaDePrueba(id: 'dos'),
        ],
        seo: seo,
      );
      expect(catalogo.buscar('dos')?.id, 'dos');
      expect(catalogo.buscar('tres'), isNull);
    });

    test('rechaza un horizonte de reserva menor que 1 mes', () {
      expect(() => CatalogoCabanas(cabanas: [cabanaDePrueba()], seo: seo, mesesHaciaAdelante: 0), throwsArgumentError);
    });

    test('rechaza ids repetidos', () {
      expect(
        () => CatalogoCabanas(
          cabanas: [
            cabanaDePrueba(id: 'uno'),
            cabanaDePrueba(id: 'uno'),
          ],
          seo: seo,
        ),
        throwsArgumentError,
      );
    });
  });
}
