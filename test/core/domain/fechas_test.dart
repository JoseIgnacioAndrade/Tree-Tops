import 'package:test/test.dart';
import 'package:tree_tops_web/core/domain/fecha.dart';
import 'package:tree_tops_web/core/domain/mes.dart';
import 'package:tree_tops_web/core/domain/rango_fechas.dart';

void main() {
  group('Fecha', () {
    test('se lee y se escribe como AAAA-MM-DD', () {
      final fecha = Fecha.parse('2027-01-05');
      expect((fecha.anio, fecha.mes, fecha.dia), (2027, 1, 5));
      expect(fecha.toString(), '2027-01-05');
    });

    test('rechaza textos y fechas inválidas', () {
      for (final texto in ['', '2027-1-5', '05/01/2027', '2027-13-01', '2027-02-30', '2027-01-00']) {
        expect(() => Fecha.parse(texto), throwsFormatException, reason: texto);
      }
      expect(() => Fecha(2027, 2, 29), throwsArgumentError);
    });

    test('acepta el 29 de febrero en años bisiestos', () {
      expect(Fecha(2028, 2, 29).toString(), '2028-02-29');
    });

    test('siguiente cruza fin de mes y de año', () {
      expect(Fecha(2027, 1, 31).siguiente(), Fecha(2027, 2, 1));
      expect(Fecha(2027, 12, 31).siguiente(), Fecha(2028, 1, 1));
    });

    test('se compara y calcula los días entre fechas', () {
      expect(Fecha(2027, 1, 5).compareTo(Fecha(2027, 1, 6)), lessThan(0));
      expect(Fecha(2027, 1, 5) < Fecha(2027, 2, 1), isTrue);
      expect(Fecha(2027, 1, 20).diasHasta(Fecha(2027, 1, 25)), 5);
      expect(Fecha(2027, 12, 30).diasHasta(Fecha(2028, 1, 2)), 3);
    });

    test('desde un DateTime toma solo la fecha local', () {
      expect(Fecha.desde(DateTime(2027, 1, 5, 23, 59)), Fecha(2027, 1, 5));
    });
  });

  group('RangoFechas', () {
    test('cuenta las noches y lista cada una (la salida no cuenta)', () {
      final rango = RangoFechas(llegada: Fecha(2027, 1, 30), salida: Fecha(2027, 2, 2));
      expect(rango.noches, 3);
      expect(rango.cadaNoche, [Fecha(2027, 1, 30), Fecha(2027, 1, 31), Fecha(2027, 2, 1)]);
    });

    test('rechaza una salida igual o anterior a la llegada', () {
      expect(() => RangoFechas(llegada: Fecha(2027, 1, 5), salida: Fecha(2027, 1, 5)), throwsArgumentError);
      expect(() => RangoFechas(llegada: Fecha(2027, 1, 6), salida: Fecha(2027, 1, 5)), throwsArgumentError);
    });
  });

  group('Mes', () {
    test('conoce sus días', () {
      expect(Mes(2027, 2).dias.length, 28);
      expect(Mes(2028, 2).dias.length, 29);
      expect(Mes(2027, 1).dias.first, Fecha(2027, 1, 1));
      expect(Mes(2027, 1).dias.last, Fecha(2027, 1, 31));
    });

    test('avanza y retrocede cruzando el año', () {
      expect(Mes(2027, 12).siguiente(), Mes(2028, 1));
      expect(Mes(2027, 1).anterior(), Mes(2026, 12));
    });

    test('sabe si contiene una fecha y de qué mes es una fecha', () {
      expect(Mes(2027, 1).contiene(Fecha(2027, 1, 31)), isTrue);
      expect(Mes(2027, 1).contiene(Fecha(2027, 2, 1)), isFalse);
      expect(Mes.de(Fecha(2027, 3, 15)), Mes(2027, 3));
    });

    test('calcula cuántos meses hay hasta otro', () {
      expect(Mes(2027, 1).mesesHasta(Mes(2028, 1)), 12);
      expect(Mes(2027, 3).mesesHasta(Mes(2027, 1)), -2);
    });

    test('día de la semana del primer día (lunes = 1 … domingo = 7)', () {
      expect(Mes(2027, 1).diaSemanaDelPrimero, 5); // 1 de enero de 2027: viernes
    });
  });
}
