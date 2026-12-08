import 'package:jaspr/dom.dart';
import 'package:jaspr_test/jaspr_test.dart';
import 'package:tree_tops_web/features/reservas/presentation/components/formulario_reserva.dart';
import 'package:tree_tops_web/features/reservas/presentation/pages/reservar_page.dart';

void main() {
  testComponents('tiene un solo h1 y el formulario con el resumen del catálogo', (tester) async {
    tester.pumpComponent(const ReservarPage(cabanasJson: '[]'));

    expect(find.descendant(of: find.tag('h1'), matching: find.text('Solicitar reserva')), findsOneComponent);
    expect(find.tag('h1'), findsOneComponent);
    final formulario = find.byType(FormularioReserva).evaluate().single.component as FormularioReserva;
    expect(formulario.cabanasJson, '[]');
    // En el servidor (pre-render) el formulario todavía no lee la URL.
    expect(find.text('Cargando…'), findsOneComponent);
    expect(find.byType(main_), findsOneComponent);
  });
}
