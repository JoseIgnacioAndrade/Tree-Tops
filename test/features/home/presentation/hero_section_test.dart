import 'package:jaspr/dom.dart';
import 'package:jaspr_test/jaspr_test.dart';
import 'package:tree_tops_web/core/domain/imagen.dart';
import 'package:tree_tops_web/core/domain/seo.dart';
import 'package:tree_tops_web/features/home/domain/entities/contenido_home.dart';
import 'package:tree_tops_web/features/home/presentation/components/hero_section.dart';

ContenidoHome contenidoDePrueba({String frase = 'Frase ficticia de prueba', String ubicacion = 'Lugar ficticio'}) =>
    ContenidoHome(
      titulo: 'Tree Tops',
      frase: frase,
      presentacion: 'Presentación ficticia',
      ubicacion: ubicacion,
      imagenPrincipal: Imagen(ruta: '/images/prueba.webp', alt: 'Imagen ficticia de prueba'),
      textoBotonReserva: 'Reservar',
      seo: const Seo(titulo: 'Título', descripcion: 'Descripción'),
    );

void main() {
  testComponents('muestra el título como h1 y la frase como subtítulo', (tester) async {
    tester.pumpComponent(HeroSection(contenido: contenidoDePrueba()));

    expect(find.descendant(of: find.tag('h1'), matching: find.text('Tree Tops')), findsOneComponent);
    expect(find.text('Frase ficticia de prueba'), findsOneComponent);
  });

  testComponents('si la frase sigue PENDIENTE, el subtítulo es la ubicación', (tester) async {
    tester.pumpComponent(HeroSection(contenido: contenidoDePrueba(frase: 'PENDIENTE')));

    expect(find.text('PENDIENTE'), findsNothing);
    expect(find.text('Lugar ficticio'), findsOneComponent);
  });

  testComponents('la presentación no va en la portada (tiene su propia sección)', (tester) async {
    tester.pumpComponent(HeroSection(contenido: contenidoDePrueba()));

    expect(find.text('Presentación ficticia'), findsNothing);
  });

  testComponents('muestra la imagen principal con su texto alternativo, sin carga diferida', (tester) async {
    tester.pumpComponent(HeroSection(contenido: contenidoDePrueba()));

    expect(
      find.byComponentPredicate(
        (c) => c is img && c.src == '/images/prueba.webp' && c.alt == 'Imagen ficticia de prueba' && c.loading == null,
      ),
      findsOneComponent,
    );
  });

  testComponents('"Reservar" lleva al catálogo y "Conocer las cabañas" baja a la sección', (tester) async {
    tester.pumpComponent(HeroSection(contenido: contenidoDePrueba()));

    expect(find.byComponentPredicate((c) => c is a && c.href == '/cabanas'), findsOneComponent);
    expect(find.text('Reservar'), findsOneComponent);
    expect(find.byComponentPredicate((c) => c is a && c.href == '/#nuestras-cabanas'), findsOneComponent);
    expect(find.text('Conocer las cabañas'), findsOneComponent);
  });

  group('portada con varias fotos', () {
    final fotos = [
      Imagen(ruta: '/images/uno.webp', alt: 'Foto ficticia uno'),
      Imagen(ruta: '/images/dos.webp', alt: 'Foto ficticia dos'),
      Imagen(ruta: '/images/tres.webp', alt: 'Foto ficticia tres'),
    ];

    testComponents('muestra todas las fotos con su alt, en lugar de la imagen principal', (tester) async {
      tester.pumpComponent(HeroSection(contenido: contenidoDePrueba(), fotos: fotos));

      expect(find.tag('img'), findsNComponents(3));
      for (final foto in fotos) {
        expect(
          find.byComponentPredicate((c) => c is img && c.src == foto.ruta && c.alt == foto.alt),
          findsOneComponent,
        );
      }
      expect(find.byComponentPredicate((c) => c is img && c.src == '/images/prueba.webp'), findsNothing);
    });

    testComponents('tiene una casilla "Pausar fotos" con su etiqueta', (tester) async {
      tester.pumpComponent(HeroSection(contenido: contenidoDePrueba(), fotos: fotos));

      expect(
        find.byComponentPredicate((c) => c is input && c.type == InputType.checkbox && c.id == 'portada-pausa'),
        findsOneComponent,
      );
      expect(find.byComponentPredicate((c) => c is label && c.htmlFor == 'portada-pausa'), findsOneComponent);
      expect(find.text('Pausar fotos'), findsOneComponent);
    });

    testComponents('con una sola foto no hay casilla de pausa', (tester) async {
      tester.pumpComponent(HeroSection(contenido: contenidoDePrueba(), fotos: [fotos.first]));

      expect(find.tag('img'), findsOneComponent);
      expect(find.tag('input'), findsNothing);
    });

    testComponents('sin fotos usa la imagen principal del contenido', (tester) async {
      tester.pumpComponent(HeroSection(contenido: contenidoDePrueba(), fotos: const []));

      expect(find.byComponentPredicate((c) => c is img && c.src == '/images/prueba.webp'), findsOneComponent);
    });
  });
}
