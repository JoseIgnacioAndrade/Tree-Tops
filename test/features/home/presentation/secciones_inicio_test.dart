import 'package:jaspr/dom.dart';
import 'package:jaspr_test/jaspr_test.dart';
import 'package:tree_tops_web/core/domain/imagen.dart';
import 'package:tree_tops_web/core/domain/seo.dart';
import 'package:tree_tops_web/features/cabanas/domain/entities/cabana.dart';
import 'package:tree_tops_web/features/cabanas/domain/entities/catalogo_cabanas.dart';
import 'package:tree_tops_web/features/cabanas/domain/entities/precio_estadia.dart';
import 'package:tree_tops_web/features/home/presentation/components/secciones_inicio.dart';

Cabana cabana(String id, String nombre, {int estadia = 5}) => Cabana(
  id: id,
  nombre: nombre,
  descripcion: 'Descripción ficticia',
  capacidad: 4,
  comodidades: const ['Comodidad ficticia'],
  precio: PrecioEstadia(dolares: 100, noches: 5),
  estadiaMinimaNoches: estadia,
  fotos: [Imagen(ruta: '/images/$id.webp', alt: 'Foto ficticia de $nombre')],
  metaDescripcion: 'Meta',
);

void main() {
  final catalogo = CatalogoCabanas(
    cabanas: [cabana('uno', 'Cabaña Uno', estadia: 7), cabana('dos', 'Cabaña Dos')],
    seo: const Seo(titulo: 'Cabañas', descripcion: 'Descripción'),
  );

  group('datosDelLodge', () {
    test('cantidad de cabañas y estadía mínima; la ubicación solo si no es ya el subtítulo', () {
      expect(datosDelLodge(ubicacion: 'Lugar ficticio', fraseEsPendiente: false, catalogo: catalogo), [
        'Lugar ficticio',
        '2 cabañas',
        'Desde 5 noches',
      ]);
      expect(datosDelLodge(ubicacion: 'Lugar ficticio', fraseEsPendiente: true, catalogo: catalogo), [
        '2 cabañas',
        'Desde 5 noches',
      ]);
    });

    test('usa el singular con una sola cabaña y omite la ubicación pendiente', () {
      final unaSola = CatalogoCabanas(cabanas: [cabana('uno', 'Cabaña Uno')], seo: catalogo.seo);

      expect(datosDelLodge(ubicacion: 'PENDIENTE', fraseEsPendiente: false, catalogo: unaSola), [
        '1 cabaña',
        'Desde 5 noches',
      ]);
    });
  });

  group('PresentacionLodge', () {
    testComponents('muestra el texto bajo un h2', (tester) async {
      tester.pumpComponent(const PresentacionLodge(titulo: 'Tree Tops', texto: 'Texto ficticio'));

      expect(find.descendant(of: find.tag('h2'), matching: find.text('Bienvenidos a Tree Tops')), findsOneComponent);
      expect(find.text('Texto ficticio'), findsOneComponent);
    });

    testComponents('no muestra nada si el texto sigue PENDIENTE', (tester) async {
      tester.pumpComponent(const PresentacionLodge(titulo: 'Tree Tops', texto: 'PENDIENTE'));

      expect(find.tag('section'), findsNothing);
    });
  });

  group('NuestrasCabanas', () {
    testComponents('es una sección con id para el enlace de la portada y un h2', (tester) async {
      tester.pumpComponent(NuestrasCabanas(catalogo: catalogo));

      expect(find.byComponentPredicate((c) => c is section && c.id == 'nuestras-cabanas'), findsOneComponent);
      expect(find.descendant(of: find.tag('h2'), matching: find.text('Nuestras cabañas')), findsOneComponent);
    });

    testComponents('muestra una tarjeta por cabaña con el nombre como h3', (tester) async {
      tester.pumpComponent(NuestrasCabanas(catalogo: catalogo));

      expect(find.tag('article'), findsNComponents(2));
      expect(find.descendant(of: find.tag('h3'), matching: find.text('Cabaña Uno')), findsOneComponent);
      expect(find.descendant(of: find.tag('h3'), matching: find.text('Cabaña Dos')), findsOneComponent);
    });
  });

  group('LlamadoFinal', () {
    testComponents('invita a reservar con un enlace a las cabañas', (tester) async {
      tester.pumpComponent(const LlamadoFinal());

      expect(find.tag('h2'), findsOneComponent);
      expect(find.byComponentPredicate((c) => c is a && c.href == '/cabanas'), findsOneComponent);
    });
  });
}
