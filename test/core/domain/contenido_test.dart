import 'package:test/test.dart';
import 'package:tree_tops_web/core/domain/contenido.dart';

void main() {
  group('esPendiente', () {
    test('un texto PENDIENTE está pendiente, con o sin espacios', () {
      expect(esPendiente('PENDIENTE'), isTrue);
      expect(esPendiente('  PENDIENTE \n'), isTrue);
    });

    test('un texto vacío está pendiente', () {
      expect(esPendiente(''), isTrue);
      expect(esPendiente('   '), isTrue);
    });

    test('un texto real no está pendiente, aunque mencione la palabra', () {
      expect(esPendiente('A 35 minutos de Quito'), isFalse);
      expect(esPendiente('Pago PENDIENTE al llegar'), isFalse);
    });
  });
}
