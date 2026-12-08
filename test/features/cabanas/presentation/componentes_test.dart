import 'package:jaspr/dom.dart';
import 'package:jaspr_test/jaspr_test.dart';
import 'package:tree_tops_web/core/domain/imagen.dart';
import 'package:tree_tops_web/features/cabanas/domain/entities/cabana.dart';
import 'package:tree_tops_web/features/cabanas/domain/entities/precio_estadia.dart';
import 'package:tree_tops_web/features/cabanas/presentation/components/cabana_card.dart';
import 'package:tree_tops_web/features/cabanas/presentation/components/cabana_detalle.dart';
import 'package:tree_tops_web/features/cabanas/presentation/components/seccion_disponibilidad.dart';
import 'package:tree_tops_web/features/disponibilidad/presentation/components/disponibilidad_calendario.dart';

void main() {
  final cabana = Cabana(
    id: 'cabana-uno',
    nombre: 'Cabaña Uno',
    descripcion: 'Descripción ficticia uno',
    capacidad: 4,
    comodidades: const ['Chimenea ficticia', 'Baño ficticio'],
    precio: PrecioEstadia(dolares: 100, noches: 5),
    estadiaMinimaNoches: 5,
    fotos: [
      Imagen(ruta: '/images/a.webp', alt: 'Foto ficticia A'),
      Imagen(ruta: '/images/b.webp', alt: 'Foto ficticia B'),
    ],
    metaDescripcion: 'Meta',
  );

  Finder imagen(String ruta, String alt) => find.byComponentPredicate((c) => c is img && c.src == ruta && c.alt == alt);

  group('CabanaCard', () {
    testComponents('es un article con el nombre como h2 enlazado al detalle', (tester) async {
      tester.pumpComponent(CabanaCard(cabana: cabana));

      expect(find.tag('article'), findsOneComponent);
      final enlace = find.byComponentPredicate((c) => c is a && c.href == '/cabanas/cabana-uno');
      expect(find.descendant(of: find.tag('h2'), matching: enlace), findsOneComponent);
      expect(find.text('Cabaña Uno'), findsOneComponent);
    });

    testComponents('muestra la primera foto, la capacidad y el precio', (tester) async {
      tester.pumpComponent(CabanaCard(cabana: cabana));

      expect(imagen('/images/a.webp', 'Foto ficticia A'), findsOneComponent);
      expect(imagen('/images/b.webp', 'Foto ficticia B'), findsNothing);
      expect(find.text('Hasta 4 huéspedes'), findsOneComponent);
      expect(find.text(r'$100 por 5 noches'), findsOneComponent);
    });
  });

  group('CabanaCard en otras páginas', () {
    testComponents('puede usar h3 como título (por ejemplo, dentro de una sección con h2)', (tester) async {
      tester.pumpComponent(CabanaCard(cabana: cabana, nivelTitulo: 3));

      final enlace = find.byComponentPredicate((c) => c is a && c.href == '/cabanas/cabana-uno');
      expect(find.descendant(of: find.tag('h3'), matching: enlace), findsOneComponent);
      expect(find.tag('h2'), findsNothing);
    });

    testComponents('la foto se carga en diferido (lazy)', (tester) async {
      tester.pumpComponent(CabanaCard(cabana: cabana));

      expect(find.byComponentPredicate((c) => c is img && c.loading == MediaLoading.lazy), findsOneComponent);
    });
  });

  group('Ubicación (spec 010)', () {
    final conUbicacion = Cabana(
      id: 'cabana-uno',
      nombre: 'Cabaña Uno',
      descripcion: 'Descripción ficticia uno',
      capacidad: 4,
      comodidades: const ['Chimenea ficticia'],
      precio: PrecioEstadia(dolares: 100, noches: 5),
      estadiaMinimaNoches: 5,
      fotos: [Imagen(ruta: '/images/a.webp', alt: 'Foto ficticia A')],
      metaDescripcion: 'Meta',
      ubicacion: 'Lugar Ficticio, Ciudad, País',
    );

    testComponents('el detalle muestra la sección Ubicación con el aviso y el mapa en pestaña nueva', (tester) async {
      tester.pumpComponent(CabanaDetalle(cabana: conUbicacion));

      expect(find.text('Ubicación'), findsOneComponent);
      expect(find.text('Lugar Ficticio, Ciudad, País'), findsOneComponent);
      expect(find.textContaining('aproximada'), findsOneComponent);
      final mapa = find.byComponentPredicate(
        (c) =>
            c is a &&
            c.href == 'https://www.google.com/maps/search/?api=1&query=Lugar%20Ficticio%2C%20Ciudad%2C%20Pa%C3%ADs' &&
            c.target == Target.blank &&
            c.attributes?['rel'] == 'noopener noreferrer',
      );
      expect(mapa, findsOneComponent);
      expect(find.descendant(of: mapa, matching: find.text(' (se abre en una pestaña nueva)')), findsOneComponent);
    });

    testComponents('la tarjeta muestra la ubicación sin el país', (tester) async {
      tester.pumpComponent(CabanaCard(cabana: conUbicacion));

      expect(find.text('Lugar Ficticio, Ciudad'), findsOneComponent);
    });

    testComponents('sin ubicación no hay sección ni dato en la tarjeta', (tester) async {
      tester.pumpComponent(div([CabanaDetalle(cabana: cabana), CabanaCard(cabana: cabana)]));

      expect(find.text('Ubicación'), findsNothing);
      expect(find.textContaining('aproximada'), findsNothing);
    });
  });

  group('CabanaDetalle', () {
    testComponents('muestra descripción, capacidad, precio y estadía mínima', (tester) async {
      tester.pumpComponent(CabanaDetalle(cabana: cabana));

      expect(find.text('Descripción ficticia uno'), findsOneComponent);
      expect(find.text('Hasta 4 huéspedes'), findsOneComponent);
      expect(find.text(r'$100 por 5 noches'), findsOneComponent);
      expect(find.text('Estadía mínima: 5 noches'), findsOneComponent);
    });

    testComponents('muestra las comodidades como lista', (tester) async {
      tester.pumpComponent(CabanaDetalle(cabana: cabana));

      expect(find.descendant(of: find.tag('ul'), matching: find.tag('li')), findsNComponents(2));
      expect(find.text('Chimenea ficticia'), findsOneComponent);
    });

    testComponents('la lista de comodidades tiene su clase para mostrarse en columnas', (tester) async {
      tester.pumpComponent(CabanaDetalle(cabana: cabana));

      expect(find.byComponentPredicate((c) => c is ul && c.classes == 'cabana-comodidades'), findsOneComponent);
    });

    testComponents('muestra todas las fotos con su texto alternativo', (tester) async {
      tester.pumpComponent(CabanaDetalle(cabana: cabana));

      expect(imagen('/images/a.webp', 'Foto ficticia A'), findsOneComponent);
      expect(imagen('/images/b.webp', 'Foto ficticia B'), findsOneComponent);
    });

    // Jaspr agrega <base href="/">: un href "#disponibilidad" llevaría a "/#disponibilidad".
    testComponents('enlaza a la sección de disponibilidad de la misma cabaña', (tester) async {
      tester.pumpComponent(CabanaDetalle(cabana: cabana));

      expect(
        find.byComponentPredicate((c) => c is a && c.href == '/cabanas/cabana-uno#disponibilidad'),
        findsOneComponent,
      );
      expect(find.text('Consultar disponibilidad'), findsOneComponent);
      expect(find.byComponentPredicate((c) => c is section && c.id == 'disponibilidad'), findsOneComponent);
    });
  });

  group('SeccionDisponibilidad (spec 008)', () {
    testComponents('pasa al calendario el enlace de Airbnb de la cabaña', (tester) async {
      final conAirbnb = Cabana(
        id: 'cabana-uno',
        nombre: 'Cabaña Uno',
        descripcion: 'D',
        capacidad: 4,
        comodidades: const [],
        precio: PrecioEstadia(dolares: 100, noches: 5),
        estadiaMinimaNoches: 5,
        fotos: [Imagen(ruta: '/images/uno.webp', alt: 'Foto ficticia')],
        metaDescripcion: 'M',
        airbnb: Uri.parse('https://airbnb.ejemplo.test/rooms/1'),
      );
      tester.pumpComponent(SeccionDisponibilidad(cabana: conAirbnb, mesesHaciaAdelante: 12));

      expect(
        find.byComponentPredicate(
          (c) => c is DisponibilidadCalendario && c.enlaceAirbnb == 'https://airbnb.ejemplo.test/rooms/1',
        ),
        findsOneComponent,
      );
    });
  });
}
