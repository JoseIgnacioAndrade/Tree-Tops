import 'package:mocktail/mocktail.dart';
import 'package:test/test.dart';
import 'package:tree_tops_web/core/domain/fallos.dart';
import 'package:tree_tops_web/core/domain/fecha.dart';
import 'package:tree_tops_web/core/domain/mes.dart';
import 'package:tree_tops_web/core/domain/rango_fechas.dart';
import 'package:tree_tops_web/core/domain/result.dart';
import 'package:tree_tops_web/features/disponibilidad/domain/entities/seleccion.dart';
import 'package:tree_tops_web/features/disponibilidad/domain/repositories/disponibilidad_repository.dart';
import 'package:tree_tops_web/features/disponibilidad/domain/usecases/consultar_disponibilidad.dart';
import 'package:tree_tops_web/features/disponibilidad/domain/usecases/evaluar_seleccion.dart';

class _RepositorioMock extends Mock implements DisponibilidadRepository {}

Fecha f(String iso) => Fecha.parse(iso);

void main() {
  setUpAll(() => registerFallbackValue(Mes(2027, 1)));

  group('Seleccion.elegir', () {
    test('el primer día elegido es la llegada', () {
      final s = const Seleccion.vacia().elegir(f('2027-01-20'));
      expect((s.llegada, s.salida), (f('2027-01-20'), null));
    });

    test('un día posterior a la llegada es la salida', () {
      final s = const Seleccion.vacia().elegir(f('2027-01-20')).elegir(f('2027-01-25'));
      expect((s.llegada, s.salida), (f('2027-01-20'), f('2027-01-25')));
    });

    test('un día igual o anterior a la llegada pasa a ser la nueva llegada', () {
      final s = const Seleccion.vacia().elegir(f('2027-01-20')).elegir(f('2027-01-18'));
      expect((s.llegada, s.salida), (f('2027-01-18'), null));
    });

    test('con un rango completo, el siguiente día empieza una selección nueva', () {
      final s = const Seleccion.vacia().elegir(f('2027-01-20')).elegir(f('2027-01-25')).elegir(f('2027-02-01'));
      expect((s.llegada, s.salida), (f('2027-02-01'), null));
    });
  });

  group('EvaluarSeleccion', () {
    const evaluar = EvaluarSeleccion();
    final ocupadas = {for (var d = 10; d <= 14; d++) f('2027-01-${d.toString().padLeft(2, '0')}')};

    EstadoSeleccion evaluarRango(String llegada, String? salida) => evaluar(
      Seleccion(llegada: f(llegada), salida: salida == null ? null : f(salida)),
      ocupadas: ocupadas,
      estadiaMinimaNoches: 5,
    );

    test('sin selección', () {
      expect(evaluar(const Seleccion.vacia(), ocupadas: ocupadas, estadiaMinimaNoches: 5), isA<SinSeleccion>());
    });

    test('solo con llegada', () {
      expect(evaluarRango('2027-01-20', null), isA<SoloLlegada>());
    });

    test('rango libre de 5 noches o más es válido', () {
      final estado = evaluarRango('2027-01-20', '2027-01-25');
      expect(estado, isA<Valida>());
      expect((estado as Valida).rango, RangoFechas(llegada: f('2027-01-20'), salida: f('2027-01-25')));
    });

    test('menos noches que el mínimo', () {
      final estado = evaluarRango('2027-01-20', '2027-01-23');
      expect(estado, isA<MenorQueMinimo>());
      expect((estado as MenorQueMinimo).minimo, 5);
    });

    test('un rango con una noche ocupada no está disponible', () {
      expect(evaluarRango('2027-01-08', '2027-01-13'), isA<ConNochesOcupadas>());
    });

    test('la salida puede caer en una noche ocupada (se sale esa mañana)', () {
      expect(evaluarRango('2027-01-05', '2027-01-10'), isA<Valida>());
    });

    test('las noches ocupadas se revisan antes que el mínimo', () {
      expect(evaluarRango('2027-01-09', '2027-01-11'), isA<ConNochesOcupadas>());
    });
  });

  group('ConsultarDisponibilidad', () {
    test('devuelve las noches ocupadas del repositorio', () async {
      final repositorio = _RepositorioMock();
      when(
        () => repositorio.nochesOcupadas('casa-del-arbol', Mes(2027, 1)),
      ).thenAnswer((_) async => Exito({f('2027-01-10')}));

      final resultado = await ConsultarDisponibilidad(repositorio)('casa-del-arbol', Mes(2027, 1));

      expect(resultado, isA<Exito<Set<Fecha>>>());
      expect((resultado as Exito<Set<Fecha>>).valor, {f('2027-01-10')});
    });

    test('propaga el fallo del repositorio', () async {
      final repositorio = _RepositorioMock();
      when(() => repositorio.nochesOcupadas(any(), any())).thenAnswer((_) async => const Fallo(SinConexion()));

      final resultado = await ConsultarDisponibilidad(repositorio)('casa-del-arbol', Mes(2027, 1));

      expect((resultado as Fallo<Set<Fecha>>).error, isA<SinConexion>());
    });
  });
}
