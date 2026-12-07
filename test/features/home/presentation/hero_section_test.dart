import 'package:jaspr/dom.dart';
import 'package:jaspr_test/jaspr_test.dart';
import 'package:tree_tops_web/features/home/domain/entities/contenido_home.dart';
import 'package:tree_tops_web/features/home/domain/entities/imagen.dart';
import 'package:tree_tops_web/features/home/domain/entities/seo.dart';
import 'package:tree_tops_web/features/home/presentation/components/hero_section.dart';

void main() {
  final contenido = ContenidoHome(
    titulo: 'Tree Tops',
    frase: 'Frase ficticia de prueba',
    presentacion: 'Presentación ficticia',
    ubicacion: 'Lugar ficticio',
    imagenPrincipal: Imagen(ruta: '/images/prueba.webp', alt: 'Imagen ficticia de prueba'),
    textoBotonReserva: 'Reservar',
    seo: const Seo(titulo: 'Título', descripcion: 'Descripción'),
  );

  testComponents('muestra el título como h1 y la frase', (tester) async {
    tester.pumpComponent(HeroSection(contenido: contenido));

    expect(find.descendant(of: find.tag('h1'), matching: find.text('Tree Tops')), findsOneComponent);
    expect(find.text('Frase ficticia de prueba'), findsOneComponent);
    expect(find.text('Presentación ficticia'), findsOneComponent);
  });

  testComponents('muestra la imagen principal con su texto alternativo', (tester) async {
    tester.pumpComponent(HeroSection(contenido: contenido));

    expect(
      find.byComponentPredicate(
        (c) => c is img && c.src == '/images/prueba.webp' && c.alt == 'Imagen ficticia de prueba',
      ),
      findsOneComponent,
    );
  });

  testComponents('el botón "Reservar" lleva al catálogo de cabañas', (tester) async {
    tester.pumpComponent(HeroSection(contenido: contenido));

    expect(
      find.byComponentPredicate((c) => c is a && c.href == '/cabanas'),
      findsOneComponent,
    );
    expect(find.text('Reservar'), findsOneComponent);
  });
}
