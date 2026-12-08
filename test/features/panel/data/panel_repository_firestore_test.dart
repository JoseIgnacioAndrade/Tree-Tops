import 'package:mocktail/mocktail.dart';
import 'package:test/test.dart';
import 'package:tree_tops_web/core/data/firestore_rest_client.dart';
import 'package:tree_tops_web/core/domain/fallos.dart';
import 'package:tree_tops_web/core/domain/fecha.dart';
import 'package:tree_tops_web/core/domain/rango_fechas.dart';
import 'package:tree_tops_web/core/domain/result.dart';
import 'package:tree_tops_web/features/panel/data/panel_repository_firestore.dart';
import 'package:tree_tops_web/features/panel/domain/entities/reserva_gestionada.dart';
import 'package:tree_tops_web/features/panel/domain/entities/sesion_familia.dart';
import 'package:tree_tops_web/features/reservas/domain/entities/solicitud_reserva.dart';

class _ClienteMock extends Mock implements FirestoreRestClient {}

const sesion = SesionFamilia(uid: 'uid-ficticio', token: 'token-ficticio');

Fecha f(String iso) => Fecha.parse(iso);

final pendiente = ReservaGestionada(
  solicitud: SolicitudReserva(
    id: 'r1',
    cabanaId: 'casa-de-piedra',
    rango: RangoFechas(llegada: f('2027-02-01'), salida: f('2027-02-04')),
    huespedes: 2,
    nombre: 'Huésped Ficticio',
    correo: 'ficticio@ejemplo.test',
    telefono: '',
    mensaje: 'Hola',
  ),
  estado: EstadoReserva.pendiente,
);

void main() {
  late _ClienteMock cliente;
  late PanelRepositoryFirestore repositorio;

  setUpAll(() => registerFallbackValue(<Escritura>[]));

  setUp(() {
    cliente = _ClienteMock();
    repositorio = PanelRepositoryFirestore(cliente);
  });

  group('esFamilia', () {
    test('es de la familia si existe admins/{uid} (leído con su token)', () async {
      when(
        () => cliente.batchGet(['admins/uid-ficticio'], token: 'token-ficticio'),
      ).thenAnswer((_) async => const Exito({'admins/uid-ficticio': {}}));

      expect(((await repositorio.esFamilia(sesion)) as Exito<bool>).valor, isTrue);
    });

    test('no es de la familia si no existe', () async {
      when(() => cliente.batchGet(any(), token: any(named: 'token'))).thenAnswer((_) async => const Exito({}));

      expect(((await repositorio.esFamilia(sesion)) as Exito<bool>).valor, isFalse);
    });
  });

  group('listar', () {
    test('consulta por estado y convierte cada documento', () async {
      when(() => cliente.consultar('reservas', 'estado', 'pendiente', token: 'token-ficticio')).thenAnswer(
        (_) async => Exito({
          'reservas/r1': {
            'cabanaId': 'casa-de-piedra',
            'llegada': '2027-02-01',
            'salida': '2027-02-04',
            'huespedes': 2,
            'nombre': 'Huésped Ficticio',
            'correo': 'ficticio@ejemplo.test',
            'telefono': '',
            'mensaje': 'Hola',
            'estado': 'pendiente',
            'creadaEn': DateTime.utc(2026, 12),
          },
        }),
      );

      final resultado = await repositorio.listar(sesion, EstadoReserva.pendiente);

      expect((resultado as Exito<List<ReservaGestionada>>).valor, [pendiente]);
    });

    test('un documento mal formado es ErrorInesperado', () async {
      when(() => cliente.consultar(any(), any(), any(), token: any(named: 'token'))).thenAnswer(
        (_) async => const Exito({
          'reservas/r1': {'nombre': 'Sin fechas'},
        }),
      );

      expect(((await repositorio.listar(sesion, EstadoReserva.pendiente)) as Fallo).error, isA<ErrorInesperado>());
    });

    test('propaga el fallo del cliente', () async {
      when(
        () => cliente.consultar(any(), any(), any(), token: any(named: 'token')),
      ).thenAnswer((_) async => const Fallo(SesionExpirada()));

      expect(((await repositorio.listar(sesion, EstadoReserva.aprobada)) as Fallo).error, isA<SesionExpirada>());
    });
  });

  group('aprobar', () {
    test('un solo commit: la reserva pasa a aprobada y se crea cada noche', () async {
      when(() => cliente.commit(any(), token: any(named: 'token'))).thenAnswer((_) async => const Exito(null));

      expect(await repositorio.aprobar(sesion, pendiente), isA<Exito<void>>());

      final escrituras = verify(() => cliente.commit(captureAny(), token: 'token-ficticio')).captured.single;
      expect(escrituras, [
        const ActualizarCampos('reservas/r1', {'estado': 'aprobada'}, marcasDeTiempoDelServidor: ['decididaEn']),
        for (final noche in ['2027-02-01', '2027-02-02', '2027-02-03'])
          CrearDocumento('ocupacion/casa-de-piedra_$noche', {
            'cabanaId': 'casa-de-piedra',
            'fecha': noche,
            'reservaId': 'r1',
          }),
      ]);
    });

    test('si una noche ya existe (precondición) es NochesOcupadas', () async {
      when(
        () => cliente.commit(any(), token: any(named: 'token')),
      ).thenAnswer((_) async => const Fallo(PrecondicionFallida()));

      expect(((await repositorio.aprobar(sesion, pendiente)) as Fallo).error, isA<NochesOcupadas>());
    });
  });

  test('rechazar cambia solo el estado', () async {
    when(() => cliente.commit(any(), token: any(named: 'token'))).thenAnswer((_) async => const Exito(null));

    expect(await repositorio.rechazar(sesion, pendiente), isA<Exito<void>>());

    verify(
      () => cliente.commit([
        const ActualizarCampos('reservas/r1', {'estado': 'rechazada'}, marcasDeTiempoDelServidor: ['decididaEn']),
      ], token: 'token-ficticio'),
    ).called(1);
  });

  test('nochesOcupadas consulta ocupacion y devuelve las fechas encontradas', () async {
    when(() => cliente.batchGet(any())).thenAnswer(
      (_) async => const Exito({
        'ocupacion/casa-de-piedra_2027-02-02': {'fecha': '2027-02-02'},
      }),
    );

    final resultado = await repositorio.nochesOcupadas('casa-de-piedra', [f('2027-02-01'), f('2027-02-02')]);

    expect((resultado as Exito<Set<Fecha>>).valor, {f('2027-02-02')});
    verify(
      () => cliente.batchGet(['ocupacion/casa-de-piedra_2027-02-01', 'ocupacion/casa-de-piedra_2027-02-02']),
    ).called(1);
  });
}
