import 'package:test/test.dart';
import 'package:tree_tops_web/features/cabanas/domain/entities/precio_estadia.dart';
import 'package:tree_tops_web/features/cabanas/presentation/formatos.dart';

void main() {
  test('textoPrecio', () {
    expect(textoPrecio(PrecioEstadia(dolares: 405, noches: 5)), r'$405 por 5 noches');
    expect(textoPrecio(PrecioEstadia(dolares: 90, noches: 1)), r'$90 por 1 noche');
  });

  test('textoCapacidad', () {
    expect(textoCapacidad(4), 'Hasta 4 huéspedes');
    expect(textoCapacidad(1), 'Hasta 1 huésped');
    expect(textoCapacidad(null), 'Capacidad por confirmar');
  });

  test('urlMapa: búsqueda de Google Maps con el lugar codificado (spec 010)', () {
    final url = Uri.parse(urlMapa('Alangasí, Quito, Ecuador'));
    expect(url.origin + url.path, 'https://www.google.com/maps/search/');
    expect(url.queryParameters, {'api': '1', 'query': 'Alangasí, Quito, Ecuador'});
  });

  test('textoUbicacionCorta: sin el país', () {
    expect(textoUbicacionCorta('Alangasí, Quito, Ecuador'), 'Alangasí, Quito');
    expect(textoUbicacionCorta('Alangasí'), 'Alangasí');
  });

  test('textoEstadiaMinima', () {
    expect(textoEstadiaMinima(5), 'Estadía mínima: 5 noches');
    expect(textoEstadiaMinima(1), 'Estadía mínima: 1 noche');
  });
}
