import 'package:test/test.dart';
import 'package:tree_tops_web/core/data/generador_ids.dart';

void main() {
  test('genera ids de 20 letras y números, distintos cada vez', () {
    final ids = {for (var i = 0; i < 100; i++) generarIdAleatorio()};

    expect(ids, hasLength(100));
    for (final id in ids) {
      expect(id, matches(RegExp(r'^[A-Za-z0-9]{20}$')));
    }
  });
}
