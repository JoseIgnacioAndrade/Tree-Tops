import 'package:mocktail/mocktail.dart';
import 'package:test/test.dart';
import 'package:tree_tops_web/core/domain/fallos.dart';
import 'package:tree_tops_web/core/domain/fecha.dart';
import 'package:tree_tops_web/core/domain/mes.dart';
import 'package:tree_tops_web/core/domain/rango_fechas.dart';
import 'package:tree_tops_web/core/domain/result.dart';
import 'package:tree_tops_web/features/cabanas/domain/entities/precio_estadia.dart';
import 'package:tree_tops_web/features/disponibilidad/domain/repositories/disponibilidad_repository.dart';
import 'package:tree_tops_web/features/reservas/domain/entities/cabana_reservable.dart';
import 'package:tree_tops_web/features/reservas/domain/entities/datos_solicitud.dart';
import 'package:tree_tops_web/features/reservas/domain/entities/parametros_reserva.dart';
import 'package:tree_tops_web/features/reservas/domain/entities/solicitud_reserva.dart';
import 'package:tree_tops_web/features/reservas/domain/repositories/reserva_repository.dart';
import 'package:tree_tops_web/features/reservas/domain/usecases/solicitar_reserva.dart';
import 'package:tree_tops_web/features/reservas/domain/usecases/validar_solicitud.dart';

class _DisponibilidadMock extends Mock implements DisponibilidadRepository {}

class _ReservasMock extends Mock implements ReservaRepository {}

Fecha f(String iso) => Fecha.parse(iso);

final casaDelArbol = CabanaReservable(
  id: 'casa-del-arbol',
  nombre: 'Casa del Árbol',
  capacidad: 4,
  precio: PrecioEstadia(dolares: 405, noches: 5),
  estadiaMinimaNoches: 5,
);

const datosValidos = DatosSolicitud(nombre: 'Huésped Ficticio', correo: 'huesped@ejemplo.test', huespedes: '2');

void main() {
  group('ValidarSolicitud', () {
    const validar = ValidarSolicitud();

    Map<CampoReserva, String> errores(DatosSolicitud datos, {int? capacidad = 4}) =>
        validar(datos, capacidad: capacidad);

    test('datos completos no tienen errores', () {
      expect(errores(datosValidos), isEmpty);
      expect(errores(const DatosSolicitud(nombre: 'Ana', telefono: '+593 99 000 0000', huespedes: '1')), isEmpty);
    });

    test('formulario vacío: nombre, contacto y huéspedes', () {
      expect(errores(const DatosSolicitud()), {
        CampoReserva.nombre: 'Escribe tu nombre',
        CampoReserva.correo: 'Escribe un correo o un teléfono',
        CampoReserva.huespedes: 'Escribe cuántos huéspedes vienen',
      });
    });

    test('un texto con solo espacios cuenta como vacío', () {
      expect(errores(datosValidos.con(CampoReserva.nombre, '   '))[CampoReserva.nombre], 'Escribe tu nombre');
    });

    test('nombre de más de 80 caracteres', () {
      expect(errores(datosValidos.con(CampoReserva.nombre, 'a' * 81)), {
        CampoReserva.nombre: 'El nombre puede tener hasta 80 caracteres',
      });
      expect(errores(datosValidos.con(CampoReserva.nombre, 'a' * 80)), isEmpty);
    });

    test('correo con formato inválido', () {
      for (final correo in ['ana.ficticia@', 'ana', 'ana@ejemplo', 'a b@ejemplo.test', '${'a' * 111}@ejemplo.test']) {
        expect(
          errores(datosValidos.con(CampoReserva.correo, correo)),
          {CampoReserva.correo: 'Escribe un correo válido'},
          reason: correo,
        );
      }
    });

    test('teléfono con formato inválido', () {
      for (final telefono in ['abc', '123', '+593-99-000', '1' * 21]) {
        expect(
          errores(datosValidos.con(CampoReserva.telefono, telefono)),
          {CampoReserva.telefono: 'Escribe un teléfono válido'},
          reason: telefono,
        );
      }
    });

    test('huéspedes que no son un número entero positivo', () {
      for (final huespedes in ['0', '-1', '2.5', 'dos']) {
        expect(
          errores(datosValidos.con(CampoReserva.huespedes, huespedes)),
          {CampoReserva.huespedes: 'Escribe un número de huéspedes válido'},
          reason: huespedes,
        );
      }
    });

    test('más huéspedes que la capacidad de la cabaña', () {
      expect(errores(datosValidos.con(CampoReserva.huespedes, '5')), {
        CampoReserva.huespedes: 'Esta cabaña admite hasta 4 huéspedes',
      });
      expect(errores(datosValidos.con(CampoReserva.huespedes, '4')), isEmpty);
      expect(errores(datosValidos.con(CampoReserva.huespedes, '2'), capacidad: 1), {
        CampoReserva.huespedes: 'Esta cabaña admite hasta 1 huésped',
      });
    });

    test('sin capacidad confirmada se aplica el tope general de 20', () {
      expect(errores(datosValidos.con(CampoReserva.huespedes, '20'), capacidad: null), isEmpty);
      expect(errores(datosValidos.con(CampoReserva.huespedes, '21'), capacidad: null), {
        CampoReserva.huespedes: 'Escribe un número de huéspedes válido',
      });
    });

    test('mensaje de más de 500 caracteres', () {
      expect(errores(datosValidos.con(CampoReserva.mensaje, 'a' * 501)), {
        CampoReserva.mensaje: 'El mensaje puede tener hasta 500 caracteres',
      });
      expect(errores(datosValidos.con(CampoReserva.mensaje, 'a' * 500)), isEmpty);
    });
  });

  group('DatosSolicitud', () {
    test('con() cambia un solo campo y valor() lo lee', () {
      final datos = const DatosSolicitud().con(CampoReserva.telefono, '0990000000');
      expect(datos.valor(CampoReserva.telefono), '0990000000');
      expect(datos.valor(CampoReserva.nombre), '');
    });
  });

  group('ParametrosReserva', () {
    final hoy = f('2027-01-05');
    final cabanas = [casaDelArbol];

    EstadiaElegida? interpretar(String? cabana, String? llegada, String? salida) =>
        ParametrosReserva(cabana: cabana, llegada: llegada, salida: salida).interpretar(cabanas, hoy: hoy);

    test('parámetros válidos dan la cabaña y el rango', () {
      final estadia = interpretar('casa-del-arbol', '2027-01-20', '2027-01-25');
      expect(estadia?.cabana, casaDelArbol);
      expect(estadia?.rango, RangoFechas(llegada: f('2027-01-20'), salida: f('2027-01-25')));
    });

    test('la llegada puede ser hoy', () {
      expect(interpretar('casa-del-arbol', '2027-01-05', '2027-01-10'), isNotNull);
    });

    test('parámetros faltantes o inválidos dan null', () {
      final casos = <(String?, String?, String?)>[
        (null, null, null),
        ('casa-del-arbol', null, '2027-01-25'),
        ('casa-del-arbol', '2027-01-20', null),
        ('no-existe', '2027-01-20', '2027-01-25'),
        ('casa-del-arbol', '20/01/2027', '2027-01-25'),
        ('casa-del-arbol', '2027-02-30', '2027-03-06'),
        ('casa-del-arbol', '2027-01-25', '2027-01-20'), // salida antes de la llegada
        ('casa-del-arbol', '2027-01-20', '2027-01-20'),
        ('casa-del-arbol', '2027-01-01', '2027-01-06'), // llegada pasada
        ('casa-del-arbol', '2027-01-20', '2027-01-22'), // menos que el mínimo
      ];
      for (final (cabana, llegada, salida) in casos) {
        expect(interpretar(cabana, llegada, salida), isNull, reason: '$cabana $llegada $salida');
      }
    });
  });

  group('SolicitarReserva', () {
    late _DisponibilidadMock disponibilidad;
    late _ReservasMock reservas;
    late SolicitarReserva solicitar;
    final estadia = EstadiaElegida(
      cabana: casaDelArbol,
      rango: RangoFechas(llegada: f('2027-01-29'), salida: f('2027-02-03')),
    );

    setUpAll(() {
      registerFallbackValue(Mes(2027, 1));
      registerFallbackValue(
        SolicitudReserva(
          id: 'x',
          cabanaId: 'x',
          rango: estadia.rango,
          huespedes: 1,
          nombre: 'x',
          correo: '',
          telefono: '',
          mensaje: '',
        ),
      );
    });

    setUp(() {
      disponibilidad = _DisponibilidadMock();
      reservas = _ReservasMock();
      solicitar = SolicitarReserva(
        validar: const ValidarSolicitud(),
        disponibilidad: disponibilidad,
        reservas: reservas,
      );
      when(() => disponibilidad.nochesOcupadas(any(), any())).thenAnswer((_) async => const Exito({}));
      when(() => reservas.crear(any())).thenAnswer((_) async => const Exito(null));
    });

    test('con datos válidos y fechas libres crea la solicitud (textos recortados)', () async {
      final resultado = await solicitar(
        id: 'id-ficticio',
        estadia: estadia,
        datos: datosValidos.con(CampoReserva.nombre, '  Huésped Ficticio  ').con(CampoReserva.huespedes, ' 2 '),
      );

      final esperada = SolicitudReserva(
        id: 'id-ficticio',
        cabanaId: 'casa-del-arbol',
        rango: estadia.rango,
        huespedes: 2,
        nombre: 'Huésped Ficticio',
        correo: 'huesped@ejemplo.test',
        telefono: '',
        mensaje: '',
      );
      expect((resultado as Exito<SolicitudReserva>).valor, esperada);
      verify(() => reservas.crear(esperada)).called(1);
    });

    test('consulta cada mes que abarca la estadía', () async {
      await solicitar(id: 'id', estadia: estadia, datos: datosValidos);

      verify(() => disponibilidad.nochesOcupadas('casa-del-arbol', Mes(2027, 1))).called(1);
      verify(() => disponibilidad.nochesOcupadas('casa-del-arbol', Mes(2027, 2))).called(1);
    });

    test('con datos inválidos no consulta ni crea nada', () async {
      final resultado = await solicitar(id: 'id', estadia: estadia, datos: const DatosSolicitud());

      final error = (resultado as Fallo).error;
      expect(error, isA<DatosInvalidos>());
      expect((error as DatosInvalidos).errores, contains(CampoReserva.nombre));
      verifyNever(() => disponibilidad.nochesOcupadas(any(), any()));
      verifyNever(() => reservas.crear(any()));
    });

    test('si una noche ya está ocupada no crea la solicitud', () async {
      when(
        () => disponibilidad.nochesOcupadas('casa-del-arbol', Mes(2027, 2)),
      ).thenAnswer((_) async => Exito({f('2027-02-02')}));

      final resultado = await solicitar(id: 'id', estadia: estadia, datos: datosValidos);

      expect((resultado as Fallo).error, isA<FechasNoDisponibles>());
      verifyNever(() => reservas.crear(any()));
    });

    test('la noche de salida ocupada no impide la solicitud', () async {
      when(
        () => disponibilidad.nochesOcupadas('casa-del-arbol', Mes(2027, 2)),
      ).thenAnswer((_) async => Exito({f('2027-02-03')}));

      expect(await solicitar(id: 'id', estadia: estadia, datos: datosValidos), isA<Exito<SolicitudReserva>>());
    });

    test('propaga el fallo de la consulta de disponibilidad', () async {
      when(() => disponibilidad.nochesOcupadas(any(), any())).thenAnswer((_) async => const Fallo(SinConexion()));

      final resultado = await solicitar(id: 'id', estadia: estadia, datos: datosValidos);

      expect((resultado as Fallo).error, isA<SinConexion>());
      verifyNever(() => reservas.crear(any()));
    });

    test('propaga el fallo al guardar', () async {
      when(() => reservas.crear(any())).thenAnswer((_) async => const Fallo(SinConexion()));

      final resultado = await solicitar(id: 'id', estadia: estadia, datos: datosValidos);

      expect((resultado as Fallo).error, isA<SinConexion>());
    });
  });
}
