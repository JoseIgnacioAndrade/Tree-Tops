import 'package:jaspr/dom.dart';
import 'package:jaspr_router/jaspr_router.dart';
import 'package:jaspr_test/jaspr_test.dart';
import 'package:tree_tops_web/core/header.dart';
import 'package:tree_tops_web/features/panel/presentation/components/panel_familia.dart';
import 'package:tree_tops_web/features/panel/presentation/pages/panel_page.dart';

void main() {
  testComponents('tiene un solo h1 y el panel con el resumen del catálogo', (tester) async {
    tester.pumpComponent(const PanelPage(cabanasJson: '[]'));

    expect(find.descendant(of: find.tag('h1'), matching: find.text('Panel de la familia')), findsOneComponent);
    expect(find.tag('h1'), findsOneComponent);
    final panel = find.byType(PanelFamilia).evaluate().single.component as PanelFamilia;
    expect(panel.cabanasJson, '[]');
    // En el servidor (pre-render) no hay sesión ni red: se ve el inicio de sesión.
    expect(find.byType(form), findsOneComponent);
    expect(find.byType(main_), findsOneComponent);
  });

  testComponents('el panel no aparece en el menú público', (tester) async {
    tester.pumpComponent(
      Router(
        routes: [Route(path: '/', builder: (context, state) => const Header())],
      ),
    );

    expect(find.text('Panel'), findsNothing);
    expect(find.byComponentPredicate((c) => c is a && c.href == '/panel'), findsNothing);
  });
}
