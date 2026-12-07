import 'package:test/test.dart';
import 'package:tree_tops_web/features/home/domain/entities/imagen.dart';

void main() {
  group('Imagen', () {
    test('acepta una ruta y un texto alternativo', () {
      final imagen = Imagen(ruta: '/images/a.webp', alt: 'Vista del bosque');

      expect(imagen.ruta, '/images/a.webp');
      expect(imagen.alt, 'Vista del bosque');
    });

    test('rechaza un texto alternativo vacío o solo con espacios', () {
      expect(() => Imagen(ruta: '/images/a.webp', alt: ''), throwsArgumentError);
      expect(() => Imagen(ruta: '/images/a.webp', alt: '   '), throwsArgumentError);
    });

    test('dos imágenes con los mismos datos son iguales', () {
      expect(
        Imagen(ruta: '/images/a.webp', alt: 'Bosque'),
        Imagen(ruta: '/images/a.webp', alt: 'Bosque'),
      );
    });
  });
}
