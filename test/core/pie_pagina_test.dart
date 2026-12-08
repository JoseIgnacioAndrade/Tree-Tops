import 'package:jaspr/dom.dart';
import 'package:jaspr_test/jaspr_test.dart';
import 'package:tree_tops_web/core/pie_pagina.dart';

void main() {
  testComponents('es un footer con enlaces a Inicio y Cabañas', (tester) async {
    tester.pumpComponent(const PiePagina(anio: 2030));

    expect(find.tag('footer'), findsOneComponent);
    final inicio = find.byComponentPredicate((c) => c is a && c.href == '/');
    final cabanas = find.byComponentPredicate((c) => c is a && c.href == '/cabanas');
    expect(find.descendant(of: find.tag('footer'), matching: inicio), findsOneComponent);
    expect(find.descendant(of: find.tag('footer'), matching: cabanas), findsOneComponent);
    expect(find.text('Inicio'), findsOneComponent);
    expect(find.text('Cabañas'), findsOneComponent);
  });

  testComponents('no usa nav, para no duplicar la navegación principal', (tester) async {
    tester.pumpComponent(const PiePagina(anio: 2030));

    expect(find.tag('nav'), findsNothing);
  });

  testComponents('muestra el año que recibe', (tester) async {
    tester.pumpComponent(const PiePagina(anio: 2030));

    expect(find.text('© 2030 Tree Tops Lodge'), findsOneComponent);
  });

  testComponents('muestra el logo pequeño, cargado en diferido', (tester) async {
    tester.pumpComponent(const PiePagina(anio: 2030));

    expect(
      find.byComponentPredicate(
        (c) => c is img && c.src == '/images/logo-tree-tops.webp' && c.loading == MediaLoading.lazy && c.alt != null,
      ),
      findsOneComponent,
    );
  });
}
