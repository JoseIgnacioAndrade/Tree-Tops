import 'package:jaspr/dom.dart';
import 'package:jaspr_test/jaspr_test.dart';
import 'package:tree_tops_web/core/header.dart';

void main() {
  testComponents('muestra el logo con alt, dentro del enlace al inicio', (tester) async {
    tester.pumpComponent(const Header());

    final logo = find.byComponentPredicate(
      (c) => c is img && c.src == '/images/logo-tree-tops.webp' && c.alt == 'Logo de Tree Tops Lodge',
    );
    final inicio = find.byComponentPredicate((c) => c is a && c.href == '/');
    expect(find.descendant(of: inicio, matching: logo), findsOneComponent);
  });

  testComponents('el logo tiene tamaño fijo para que la página no salte al cargar', (tester) async {
    tester.pumpComponent(const Header());

    expect(find.byComponentPredicate((c) => c is img && c.width == 48 && c.height == 48), findsOneComponent);
  });
}
