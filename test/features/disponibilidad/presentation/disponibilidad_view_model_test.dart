import 'dart:async';

import 'package:mocktail/mocktail.dart';
import 'package:test/test.dart';
import 'package:tree_tops_web/core/domain/fallos.dart';
import 'package:tree_tops_web/core/domain/fecha.dart';
import 'package:tree_tops_web/core/domain/mes.dart';
import 'package:tree_tops_web/core/domain/reloj.dart';
import 'package:tree_tops_web/core/domain/result.dart';
import 'package:tree_tops_web/features/disponibilidad/domain/usecases/consultar_disponibilidad.dart';
import 'package:tree_tops_web/features/disponibilidad/domain/usecases/evaluar_seleccion.dart';
import 'package:tree_tops_web/features/disponibilidad/presentation/disponibilidad_view_model.dart';

class _ConsultarMock extends Mock implements ConsultarDisponibilidad {}

class _RelojFijo implements Reloj {
  const _RelojFijo(this.fecha);

  final Fecha fecha;

  @override
  Fecha hoy() => fecha;
}

Fecha f(String iso) => Fecha.parse(iso);

void main() {
  late _ConsultarMock consultar;
  late DisponibilidadViewModel vm;
  final enero = Mes(2027, 1);
  final ocupadasEnero = {for (var d = 10; d <= 14; d++) f('2027-01-${d.toString().padLeft(2, '0')}')};

  setUpAll(() => registerFallbackValue(Mes(2000, 1)));

  setUp(() {
    consultar = _ConsultarMock();
    when(() => consultar(any(), any())).thenAnswer((_) async => const Exito(<Fecha>{}));
    when(() => consultar('casa-del-arbol', enero)).thenAnswer((_) async => Exito(ocupadasEnero));
    vm = DisponibilidadViewModel(
      consultar: consultar,
      reloj: _RelojFijo(f('2027-01-05')),
      cabanaId: 'casa-del-arbol',
      estadiaMinimaNoches: 5,
      mesesHaciaAdelante: 12,
    );
  });

  CalendarioListo listo() => vm.estado as CalendarioListo;

  test('empieza cargando el mes actual y luego muestra sus noches ocupadas', () async {
    expect(vm.estado, isA<CalendarioCargando>());

    await vm.iniciar();

    expect(listo().mes, enero);
    expect(listo().hoy, f('2027-01-05'));
    expect(listo().estaOcupada(f('2027-01-10')), isTrue);
    expect(listo().estaOcupada(f('2027-01-20')), isFalse);
  });

  test('avisa a quien escucha cada vez que cambia el estado', () async {
    var cambios = 0;
    vm.alCambiar = () => cambios++;

    await vm.iniciar();

    expect(cambios, greaterThanOrEqualTo(1));
  });

  test('no se puede ir antes del mes actual ni más allá del horizonte', () async {
    await vm.iniciar();
    expect(listo().puedeIrAnterior, isFalse);
    expect(listo().puedeIrSiguiente, isTrue);

    for (var i = 0; i < 12; i++) {
      await vm.mesSiguiente();
    }
    expect(listo().mes, Mes(2028, 1));
    expect(listo().puedeIrSiguiente, isFalse);

    await vm.mesSiguiente();
    expect(listo().mes, Mes(2028, 1));

    await vm.mesAnterior();
    expect(listo().mes, Mes(2027, 12));
  });

  test('cada mes se consulta una sola vez', () async {
    await vm.iniciar();
    await vm.mesSiguiente();
    await vm.mesAnterior();

    verify(() => consultar('casa-del-arbol', enero)).called(1);
  });

  test('ignora los días pasados', () async {
    await vm.iniciar();

    await vm.elegirDia(f('2027-01-04'));

    expect(listo().evaluacion, isA<SinSeleccion>());
    expect(listo().esPasado(f('2027-01-04')), isTrue);
    expect(listo().esPasado(f('2027-01-05')), isFalse);
  });

  test('un rango válido habilita continuar con la URL de la reserva', () async {
    await vm.iniciar();

    await vm.elegirDia(f('2027-01-20'));
    expect(listo().evaluacion, isA<SoloLlegada>());
    expect(listo().urlReserva, isNull);

    await vm.elegirDia(f('2027-01-25'));
    expect(listo().evaluacion, isA<Valida>());
    expect(listo().urlReserva, '/reservar?cabana=casa-del-arbol&llegada=2027-01-20&salida=2027-01-25');
  });

  test('un rango con noches ocupadas o corto no tiene URL de reserva', () async {
    await vm.iniciar();

    await vm.elegirDia(f('2027-01-08'));
    await vm.elegirDia(f('2027-01-13'));
    expect(listo().evaluacion, isA<ConNochesOcupadas>());
    expect(listo().urlReserva, isNull);

    await vm.elegirDia(f('2027-01-20'));
    await vm.elegirDia(f('2027-01-23'));
    expect(listo().evaluacion, isA<MenorQueMinimo>());
    expect(listo().urlReserva, isNull);
  });

  test('un rango que cruza meses revisa las noches de ambos meses', () async {
    when(() => consultar('casa-del-arbol', Mes(2027, 2))).thenAnswer((_) async => Exito({f('2027-02-02')}));
    await vm.iniciar();

    await vm.elegirDia(f('2027-01-29'));
    await vm.elegirDia(f('2027-02-04'));

    expect(listo().evaluacion, isA<ConNochesOcupadas>());
  });

  test('si falla la consulta muestra el error y reintentar vuelve a consultar', () async {
    when(() => consultar('casa-del-arbol', enero)).thenAnswer((_) async => const Fallo(SinConexion()));

    await vm.iniciar();
    expect(vm.estado, isA<CalendarioError>());
    expect((vm.estado as CalendarioError).mensaje, 'No pudimos cargar la disponibilidad');

    when(() => consultar('casa-del-arbol', enero)).thenAnswer((_) async => Exito(ocupadasEnero));
    await vm.reintentar();

    expect(listo().estaOcupada(f('2027-01-10')), isTrue);
  });

  test('muestra "Cargando" mientras espera la respuesta', () async {
    final respuesta = Completer<Result<Set<Fecha>>>();
    when(() => consultar('casa-del-arbol', enero)).thenAnswer((_) => respuesta.future);

    final carga = vm.iniciar();
    expect(vm.estado, isA<CalendarioCargando>());

    respuesta.complete(Exito(ocupadasEnero));
    await carga;
    expect(vm.estado, isA<CalendarioListo>());
  });

  group('Airbnb (spec 008)', () {
    DisponibilidadViewModel conAirbnb(String? enlace) => DisponibilidadViewModel(
      consultar: consultar,
      reloj: _RelojFijo(f('2027-01-05')),
      cabanaId: 'casa-del-arbol',
      estadiaMinimaNoches: 5,
      mesesHaciaAdelante: 12,
      enlaceAirbnb: enlace,
    );

    test('con un rango válido arma el enlace de Airbnb con las fechas y conserva la solicitud directa', () async {
      final vm = conAirbnb('https://airbnb.ejemplo.test/rooms/1');
      await vm.iniciar();
      expect((vm.estado as CalendarioListo).conAirbnb, isTrue);
      expect((vm.estado as CalendarioListo).urlAirbnb, isNull);

      await vm.elegirDia(f('2027-01-20'));
      await vm.elegirDia(f('2027-01-25'));

      final estado = vm.estado as CalendarioListo;
      expect(estado.urlAirbnb, 'https://airbnb.ejemplo.test/rooms/1?check_in=2027-01-20&check_out=2027-01-25');
      expect(estado.urlReserva, '/reservar?cabana=casa-del-arbol&llegada=2027-01-20&salida=2027-01-25');
    });

    test('con un rango no válido no hay enlace a Airbnb', () async {
      final vm = conAirbnb('https://airbnb.ejemplo.test/rooms/1');
      await vm.iniciar();
      await vm.elegirDia(f('2027-01-20'));
      await vm.elegirDia(f('2027-01-23'));

      expect((vm.estado as CalendarioListo).urlAirbnb, isNull);
    });

    test('sin enlace de Airbnb la cabaña sigue como antes', () async {
      final vm = conAirbnb(null);
      await vm.iniciar();
      await vm.elegirDia(f('2027-01-20'));
      await vm.elegirDia(f('2027-01-25'));

      final estado = vm.estado as CalendarioListo;
      expect(estado.conAirbnb, isFalse);
      expect(estado.urlAirbnb, isNull);
      expect(estado.urlReserva, isNotNull);
    });
  });
}
