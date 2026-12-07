import 'package:mocktail/mocktail.dart';
import 'package:test/test.dart';
import 'package:tree_tops_web/core/domain/fallos.dart';
import 'package:tree_tops_web/core/domain/fecha.dart';
import 'package:tree_tops_web/core/domain/rango_fechas.dart';
import 'package:tree_tops_web/core/domain/result.dart';
import 'package:tree_tops_web/features/panel/domain/entities/reserva_gestionada.dart';
import 'package:tree_tops_web/features/panel/domain/entities/sesion_familia.dart';
import 'package:tree_tops_web/features/panel/domain/repositories/autenticacion_repository.dart';
import 'package:tree_tops_web/features/panel/domain/repositories/panel_repository.dart';
import 'package:tree_tops_web/features/panel/domain/usecases/aprobar_solicitud.dart';
import 'package:tree_tops_web/features/panel/domain/usecases/iniciar_sesion_familia.dart';
import 'package:tree_tops_web/features/panel/domain/usecases/listar_solicitudes.dart';
import 'package:tree_tops_web/features/panel/domain/usecases/rechazar_solicitud.dart';
import 'package:tree_tops_web/features/reservas/domain/entities/solicitud_reserva.dart';

class _AutenticacionMock extends Mock implements AutenticacionRepository {}

class _PanelMock extends Mock implements PanelRepository {}

Fecha f(String iso) => Fecha.parse(iso);

const sesion = SesionFamilia(uid: 'uid-ficticio', token: 'token-ficticio');

ReservaGestionada reserva(
  String id, {
  String nombre = 'Huésped Ficticio',
  String cabanaId = 'casa-del-arbol',
  String llegada = '2027-01-20',
  String salida = '2027-01-25',
  EstadoReserva estado = EstadoReserva.pendiente,
}) => ReservaGestionada(
  solicitud: SolicitudReserva(
    id: id,
    cabanaId: cabanaId,
    rango: RangoFechas(llegada: f(llegada), salida: f(salida)),
    huespedes: 2,
    nombre: nombre,
    correo: 'ficticio@ejemplo.test',
    telefono: '',
    mensaje: '',
  ),
  estado: estado,
);

void main() {
  late _AutenticacionMock autenticacion;
  late _PanelMock panel;

  setUpAll(() {
    registerFallbackValue(sesion);
    registerFallbackValue(EstadoReserva.pendiente);
    registerFallbackValue(reserva('x'));
  });

  setUp(() {
    autenticacion = _AutenticacionMock();
    panel = _PanelMock();
  });

  group('IniciarSesionFamilia', () {
    late IniciarSesionFamilia iniciar;

    setUp(() => iniciar = IniciarSesionFamilia(autenticacion: autenticacion, panel: panel));

    test('una cuenta de la familia obtiene su sesión (correo recortado)', () async {
      when(() => autenticacion.iniciarSesion(any(), any())).thenAnswer((_) async => const Exito(sesion));
      when(() => panel.esFamilia(sesion)).thenAnswer((_) async => const Exito(true));

      final resultado = await iniciar(correo: '  familia@ejemplo.test ', contrasena: 'clave-ficticia');

      expect((resultado as Exito<SesionFamilia>).valor, sesion);
      verify(() => autenticacion.iniciarSesion('familia@ejemplo.test', 'clave-ficticia')).called(1);
    });

    test('una cuenta que no es de la familia no tiene acceso (criterio 3)', () async {
      when(() => autenticacion.iniciarSesion(any(), any())).thenAnswer((_) async => const Exito(sesion));
      when(() => panel.esFamilia(sesion)).thenAnswer((_) async => const Exito(false));

      final resultado = await iniciar(correo: 'otro@ejemplo.test', contrasena: 'clave');

      expect((resultado as Fallo).error, isA<SinAcceso>());
    });

    test('correo o contraseña vacíos son credenciales inválidas sin llamar a la red', () async {
      expect(((await iniciar(correo: ' ', contrasena: 'x')) as Fallo).error, isA<CredencialesInvalidas>());
      expect(((await iniciar(correo: 'a@ejemplo.test', contrasena: '')) as Fallo).error, isA<CredencialesInvalidas>());
      verifyZeroInteractions(autenticacion);
    });

    test('propaga los fallos del inicio de sesión y de la comprobación', () async {
      when(
        () => autenticacion.iniciarSesion(any(), any()),
      ).thenAnswer((_) async => const Fallo(CredencialesInvalidas()));
      expect(
        ((await iniciar(correo: 'a@ejemplo.test', contrasena: 'x')) as Fallo).error,
        isA<CredencialesInvalidas>(),
      );

      when(() => autenticacion.iniciarSesion(any(), any())).thenAnswer((_) async => const Exito(sesion));
      when(() => panel.esFamilia(sesion)).thenAnswer((_) async => const Fallo(SinConexion()));
      expect(((await iniciar(correo: 'a@ejemplo.test', contrasena: 'x')) as Fallo).error, isA<SinConexion>());
    });
  });

  group('ListarSolicitudes', () {
    test('devuelve las tres listas ordenadas por llegada (y por nombre si empatan)', () async {
      when(() => panel.listar(sesion, EstadoReserva.pendiente)).thenAnswer(
        (_) async => Exito([
          reserva('a', nombre: 'Huésped Uno', llegada: '2027-02-01', salida: '2027-02-06'),
          reserva('b', nombre: 'Huésped Tres', llegada: '2027-01-12', salida: '2027-01-17'),
          reserva('c', nombre: 'Huésped Dos', llegada: '2027-01-12', salida: '2027-01-18'),
        ]),
      );
      when(() => panel.listar(sesion, EstadoReserva.aprobada)).thenAnswer(
        (_) async => Exito([
          reserva('d', llegada: '2027-03-01', salida: '2027-03-06', estado: EstadoReserva.aprobada),
          reserva('e', llegada: '2027-01-01', salida: '2027-01-06', estado: EstadoReserva.aprobada),
        ]),
      );
      when(() => panel.listar(sesion, EstadoReserva.rechazada)).thenAnswer((_) async => const Exito([]));

      final listas = ((await ListarSolicitudes(panel)(sesion)) as Exito<SolicitudesPanel>).valor;

      expect(listas.pendientes.map((r) => r.solicitud.id), ['c', 'b', 'a']);
      expect(listas.aprobadas.map((r) => r.solicitud.id), ['e', 'd']);
      expect(listas.rechazadas, isEmpty);
    });

    test('si falla una lista, falla todo', () async {
      when(() => panel.listar(sesion, any())).thenAnswer((_) async => const Exito([]));
      when(() => panel.listar(sesion, EstadoReserva.aprobada)).thenAnswer((_) async => const Fallo(SesionExpirada()));

      final resultado = await ListarSolicitudes(panel)(sesion);

      expect((resultado as Fallo).error, isA<SesionExpirada>());
    });
  });

  group('AprobarSolicitud', () {
    final pendiente = reserva('r1', llegada: '2027-01-12', salida: '2027-01-17');

    test('aprueba una solicitud pendiente', () async {
      when(() => panel.aprobar(sesion, pendiente)).thenAnswer((_) async => const Exito(null));

      expect(await AprobarSolicitud(panel)(sesion, pendiente), isA<Exito<void>>());
    });

    test('si hay noches ocupadas devuelve cuáles (criterio 7)', () async {
      when(() => panel.aprobar(sesion, pendiente)).thenAnswer((_) async => const Fallo(NochesOcupadas({})));
      when(
        () => panel.nochesOcupadas('casa-del-arbol', pendiente.solicitud.rango.cadaNoche),
      ).thenAnswer((_) async => Exito({f('2027-01-13'), f('2027-01-12')}));

      final resultado = await AprobarSolicitud(panel)(sesion, pendiente);

      expect(((resultado as Fallo).error as NochesOcupadas).noches, {f('2027-01-12'), f('2027-01-13')});
    });

    test('si no se pueden consultar las noches, igual informa el conflicto', () async {
      when(() => panel.aprobar(sesion, pendiente)).thenAnswer((_) async => const Fallo(NochesOcupadas({})));
      when(() => panel.nochesOcupadas(any(), any())).thenAnswer((_) async => const Fallo(SinConexion()));

      final resultado = await AprobarSolicitud(panel)(sesion, pendiente);

      expect(((resultado as Fallo).error as NochesOcupadas).noches, isEmpty);
    });

    test('ante un error inesperado revisa las noches: si hay ocupadas, es un conflicto', () async {
      // En producción las reglas pueden responder 403 antes que la precondición.
      when(() => panel.aprobar(sesion, pendiente)).thenAnswer((_) async => const Fallo(ErrorInesperado('403')));
      when(() => panel.nochesOcupadas(any(), any())).thenAnswer((_) async => Exito({f('2027-01-14')}));

      final resultado = await AprobarSolicitud(panel)(sesion, pendiente);

      expect(((resultado as Fallo).error as NochesOcupadas).noches, {f('2027-01-14')});
    });

    test('ante un error inesperado sin noches ocupadas, propaga el error', () async {
      when(() => panel.aprobar(sesion, pendiente)).thenAnswer((_) async => const Fallo(ErrorInesperado('403')));
      when(() => panel.nochesOcupadas(any(), any())).thenAnswer((_) async => const Exito({}));

      expect(((await AprobarSolicitud(panel)(sesion, pendiente)) as Fallo).error, isA<ErrorInesperado>());
    });

    test('solo aprueba solicitudes pendientes', () async {
      final aprobada = reserva('r2', estado: EstadoReserva.aprobada);

      expect(((await AprobarSolicitud(panel)(sesion, aprobada)) as Fallo).error, isA<ErrorInesperado>());
      verifyZeroInteractions(panel);
    });

    test('propaga otros fallos (sesión expirada)', () async {
      when(() => panel.aprobar(sesion, pendiente)).thenAnswer((_) async => const Fallo(SesionExpirada()));

      expect(((await AprobarSolicitud(panel)(sesion, pendiente)) as Fallo).error, isA<SesionExpirada>());
    });
  });

  group('RechazarSolicitud', () {
    test('rechaza una solicitud pendiente', () async {
      final pendiente = reserva('r1');
      when(() => panel.rechazar(sesion, pendiente)).thenAnswer((_) async => const Exito(null));

      expect(await RechazarSolicitud(panel)(sesion, pendiente), isA<Exito<void>>());
    });

    test('solo rechaza solicitudes pendientes', () async {
      final rechazada = reserva('r2', estado: EstadoReserva.rechazada);

      expect(((await RechazarSolicitud(panel)(sesion, rechazada)) as Fallo).error, isA<ErrorInesperado>());
      verifyZeroInteractions(panel);
    });
  });
}
