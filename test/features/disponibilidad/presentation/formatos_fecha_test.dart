import 'package:test/test.dart';
import 'package:tree_tops_web/core/domain/fecha.dart';
import 'package:tree_tops_web/core/domain/mes.dart';
import 'package:tree_tops_web/features/disponibilidad/presentation/formatos_fecha.dart';

void main() {
  test('nombre del mes', () {
    expect(textoMes(Mes(2027, 1)), 'enero 2027');
    expect(textoMes(Mes(2027, 9)), 'septiembre 2027');
    expect(textoMes(Mes(2027, 12)), 'diciembre 2027');
  });

  test('fecha corta dd/mm/aaaa', () {
    expect(textoFechaCorta(Fecha(2027, 1, 5)), '05/01/2027');
  });

  test('fecha larga para lectores de pantalla', () {
    expect(textoFechaLarga(Fecha(2027, 1, 20)), '20 de enero de 2027');
  });

  test('día ocupado para lectores de pantalla: empieza con lo que se ve', () {
    expect(textoDiaOcupado(Fecha(2027, 1, 10)), '10 ocupada, enero de 2027');
  });

  test('cantidad de noches', () {
    expect(textoNoches(1), '1 noche');
    expect(textoNoches(5), '5 noches');
  });
}
