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
}
