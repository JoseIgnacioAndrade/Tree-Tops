import 'package:jaspr/dom.dart';
import 'package:jaspr_test/jaspr_test.dart';
import 'package:tree_tops_web/core/domain/fecha.dart';
import 'package:tree_tops_web/core/domain/mes.dart';
import 'package:tree_tops_web/core/domain/rango_fechas.dart';
import 'package:tree_tops_web/features/disponibilidad/domain/entities/seleccion.dart';
import 'package:tree_tops_web/features/disponibilidad/domain/usecases/evaluar_seleccion.dart';
import 'package:tree_tops_web/features/disponibilidad/presentation/components/calendario_view.dart';
import 'package:tree_tops_web/features/disponibilidad/presentation/disponibilidad_view_model.dart';

Fecha f(String iso) => Fecha.parse(iso);

CalendarioListo listo({
  Seleccion seleccion = const Seleccion.vacia(),
  EstadoSeleccion evaluacion = const SinSeleccion(),
  bool puedeIrAnterior = false,
  String? urlReserva,
  bool conAirbnb = false,
  String? urlAirbnb,
}) => CalendarioListo(
  mes: Mes(2027, 1),
  hoy: f('2027-01-05'),
  seleccion: seleccion,
  evaluacion: evaluacion,
  puedeIrAnterior: puedeIrAnterior,
  puedeIrSiguiente: true,
  urlReserva: urlReserva,
  conAirbnb: conAirbnb,
  urlAirbnb: urlAirbnb,
  ocupadas: {f('2027-01-10')},
);

Finder botonConEtiqueta(String etiqueta) =>
    find.byComponentPredicate((c) => c is button && c.attributes?['aria-label'] == etiqueta);

Finder boton(String texto) => find.ancestor(of: find.text(texto), matching: find.byType(button));

bool desactivado(Finder finder) => (finder.evaluate().single.component as button).disabled;

void main() {
  CalendarioView vista(EstadoCalendario estado, {void Function(Fecha)? alElegir, void Function()? alReintentar}) =>
      CalendarioView(
        estado: estado,
        alMesAnterior: () {},
        alMesSiguiente: () {},
        alElegirDia: alElegir ?? (_) {},
        alReintentar: alReintentar ?? () {},
        alContinuar: (_) {},
      );

  testComponents('muestra el mes y marca las noches ocupadas con texto', (tester) async {
    tester.pumpComponent(vista(listo()));

    expect(find.descendant(of: find.tag('h3'), matching: find.text('enero 2027')), findsOneComponent);
    // La etiqueta empieza con lo que se ve, "10 Ocupada" (spec 009, criterio 4).
    final ocupado = botonConEtiqueta('10 ocupada, enero de 2027');
    expect(ocupado, findsOneComponent);
    expect(find.descendant(of: ocupado, matching: find.text('Ocupada')), findsOneComponent);
    expect(botonConEtiqueta('20 de enero de 2027, libre'), findsOneComponent);
  });

  testComponents('los días pasados están desactivados', (tester) async {
    tester.pumpComponent(vista(listo()));

    expect(desactivado(botonConEtiqueta('4 de enero de 2027, no disponible')), isTrue);
    expect(desactivado(botonConEtiqueta('5 de enero de 2027, libre')), isFalse);
  });

  testComponents('"Mes anterior" se desactiva en el primer mes', (tester) async {
    tester.pumpComponent(vista(listo()));

    expect(desactivado(boton('Mes anterior')), isTrue);
    expect(desactivado(boton('Mes siguiente')), isFalse);
  });

  testComponents('al hacer clic en un día avisa la fecha', (tester) async {
    Fecha? elegida;
    tester.pumpComponent(vista(listo(), alElegir: (dia) => elegida = dia));

    await tester.click(botonConEtiqueta('20 de enero de 2027, libre'));

    expect(elegida, f('2027-01-20'));
  });

  testComponents('un rango válido muestra el resumen y activa continuar', (tester) async {
    final rango = RangoFechas(llegada: f('2027-01-20'), salida: f('2027-01-25'));
    tester.pumpComponent(
      vista(
        listo(
          seleccion: Seleccion(llegada: rango.llegada, salida: rango.salida),
          evaluacion: Valida(rango),
          urlReserva: '/reservar?x',
        ),
      ),
    );

    expect(find.text('5 noches: del 20/01/2027 al 25/01/2027'), findsOneComponent);
    expect(desactivado(boton('Continuar con la reserva')), isFalse);
    expect(botonConEtiqueta('20 de enero de 2027, libre, seleccionada'), findsOneComponent);
  });

  testComponents('mensajes de estadía mínima y de noches ocupadas', (tester) async {
    final corto = RangoFechas(llegada: f('2027-01-20'), salida: f('2027-01-23'));
    tester.pumpComponent(vista(listo(evaluacion: MenorQueMinimo(corto, 5))));
    expect(find.text('La estadía mínima es de 5 noches'), findsOneComponent);
    expect(desactivado(boton('Continuar con la reserva')), isTrue);
  });

  testComponents('mensaje de noches ocupadas', (tester) async {
    final rango = RangoFechas(llegada: f('2027-01-08'), salida: f('2027-01-13'));
    tester.pumpComponent(vista(listo(evaluacion: ConNochesOcupadas(rango))));
    expect(find.text('Esas fechas no están disponibles'), findsOneComponent);
  });

  testComponents('mientras carga lo anuncia', (tester) async {
    tester.pumpComponent(vista(const CalendarioCargando()));

    final aviso = find.byComponentPredicate((c) => c is div && c.attributes?['aria-live'] == 'polite');
    expect(find.descendant(of: aviso, matching: find.text('Cargando…')), findsOneComponent);
  });

  testComponents('si hay error muestra el mensaje y "Reintentar"', (tester) async {
    var reintentos = 0;
    tester.pumpComponent(
      vista(const CalendarioError('No pudimos cargar la disponibilidad'), alReintentar: () => reintentos++),
    );

    expect(find.text('No pudimos cargar la disponibilidad'), findsOneComponent);
    await tester.click(boton('Reintentar'));
    expect(reintentos, 1);
  });

  group('Airbnb (spec 008)', () {
    final rango = RangoFechas(llegada: f('2027-01-20'), salida: f('2027-01-25'));
    const urlAirbnb = 'https://airbnb.ejemplo.test/rooms/1?check_in=2027-01-20&check_out=2027-01-25';

    Finder enlace(String href) => find.byComponentPredicate((c) => c is a && c.href == href);

    testComponents('con un rango válido: enlace a Airbnb en pestaña nueva y solicitud directa', (tester) async {
      tester.pumpComponent(
        vista(
          listo(
            seleccion: Seleccion(llegada: rango.llegada, salida: rango.salida),
            evaluacion: Valida(rango),
            urlReserva: '/reservar?x',
            conAirbnb: true,
            urlAirbnb: urlAirbnb,
          ),
        ),
      );

      final airbnb = enlace(urlAirbnb).evaluate().single.component as a;
      expect(airbnb.target, Target.blank);
      expect(airbnb.attributes?['rel'], 'noopener noreferrer');
      expect(find.descendant(of: enlace(urlAirbnb), matching: find.text('Reservar en Airbnb')), findsOneComponent);
      expect(
        find.descendant(of: enlace(urlAirbnb), matching: find.text(' (se abre en una pestaña nueva)')),
        findsOneComponent,
      );
      expect(
        find.descendant(of: enlace('/reservar?x'), matching: find.text('o solicitar directamente a la familia')),
        findsOneComponent,
      );
      expect(find.text('Continuar con la reserva'), findsNothing);
    });

    testComponents('sin un rango válido: Airbnb desactivado y sin solicitud directa', (tester) async {
      tester.pumpComponent(vista(listo(conAirbnb: true)));

      expect(desactivado(boton('Reservar en Airbnb')), isTrue);
      expect(find.text('o solicitar directamente a la familia'), findsNothing);
    });

    testComponents('una cabaña sin Airbnb conserva "Continuar con la reserva"', (tester) async {
      tester.pumpComponent(vista(listo(urlReserva: '/reservar?x')));

      expect(desactivado(boton('Continuar con la reserva')), isFalse);
      expect(find.text('Reservar en Airbnb'), findsNothing);
    });
  });
}
