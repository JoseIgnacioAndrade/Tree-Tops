import 'dart:async';

import 'package:mocktail/mocktail.dart';
import 'package:test/test.dart';
import 'package:tree_tops_web/core/domain/fallos.dart';
import 'package:tree_tops_web/core/domain/fecha.dart';
import 'package:tree_tops_web/core/domain/rango_fechas.dart';
import 'package:tree_tops_web/core/domain/result.dart';
import 'package:tree_tops_web/features/panel/domain/entities/reserva_gestionada.dart';
import 'package:tree_tops_web/features/panel/domain/entities/sesion_familia.dart';
import 'package:tree_tops_web/features/panel/domain/usecases/aprobar_solicitud.dart';
import 'package:tree_tops_web/features/panel/domain/usecases/iniciar_sesion_familia.dart';
import 'package:tree_tops_web/features/panel/domain/usecases/listar_solicitudes.dart';
import 'package:tree_tops_web/features/panel/domain/usecases/rechazar_solicitud.dart';
import 'package:tree_tops_web/features/panel/presentation/panel_view_model.dart';
import 'package:tree_tops_web/features/reservas/domain/entities/solicitud_reserva.dart';

class _IniciarMock extends Mock implements IniciarSesionFamilia {}

class _ListarMock extends Mock implements ListarSolicitudes {}

class _AprobarMock extends Mock implements AprobarSolicitud {}

class _RechazarMock extends Mock implements RechazarSolicitud {}

Fecha f(String iso) => Fecha.parse(iso);

const sesion = SesionFamilia(uid: 'uid-ficticio', token: 'token-ficticio');

ReservaGestionada reserva(String id, String nombre, {EstadoReserva estado = EstadoReserva.pendiente}) =>
    ReservaGestionada(
      solicitud: SolicitudReserva(
        id: id,
        cabanaId: 'casa-del-arbol',
        rango: RangoFechas(llegada: f('2027-01-12'), salida: f('2027-01-17')),
        huespedes: 3,
        nombre: nombre,
        correo: '',
        telefono: '+593 99 000 0000',
        mensaje: '',
      ),
      estado: estado,
    );

final dos = reserva('r2', 'Huésped Dos');

SolicitudesPanel listas({List<ReservaGestionada>? pendientes, List<ReservaGestionada> aprobadas = const []}) =>
    SolicitudesPanel(pendientes: pendientes ?? [dos], aprobadas: aprobadas, rechazadas: const []);

void main() {
  late _IniciarMock iniciar;
  late _ListarMock listar;
  late _AprobarMock aprobar;
  late _RechazarMock rechazar;
  late PanelViewModel viewModel;

  setUpAll(() {
    registerFallbackValue(sesion);
    registerFallbackValue(dos);
  });

  setUp(() {
    iniciar = _IniciarMock();
    listar = _ListarMock();
    aprobar = _AprobarMock();
    rechazar = _RechazarMock();
    viewModel = PanelViewModel(
      iniciarSesion: iniciar,
      listar: listar,
      aprobar: aprobar,
      rechazar: rechazar,
      nombreCabana: (id) => id == 'casa-del-arbol' ? 'Casa del Árbol' : id,
    );
    when(
      () => iniciar(
        correo: any(named: 'correo'),
        contrasena: any(named: 'contrasena'),
      ),
    ).thenAnswer((_) async => const Exito(sesion));
    when(() => listar(sesion)).thenAnswer((_) async => Exito(listas()));
  });

  Future<PanelListo> entrar() async {
    viewModel
      ..cambiarCorreo('familia@ejemplo.test')
      ..cambiarContrasena('clave-ficticia');
    await viewModel.iniciarSesion();
    return viewModel.estado as PanelListo;
  }

  group('inicio de sesión', () {
    test('empieza sin sesión y sin solicitudes (criterio 1)', () {
      expect(viewModel.estado, const PanelSinSesion());
    });

    test('con la cuenta de la familia carga las solicitudes (criterio 4)', () async {
      final estados = <EstadoPanel>[];
      viewModel.alCambiar = () => estados.add(viewModel.estado);

      final listo = await entrar();

      verify(() => iniciar(correo: 'familia@ejemplo.test', contrasena: 'clave-ficticia')).called(1);
      expect(listo.pendientes, [dos]);
      expect(estados.whereType<PanelSinSesion>().any((e) => e.entrando), isTrue);
      expect(estados, contains(isA<PanelCargando>()));
    });

    test('cada fallo tiene su mensaje y se borra la contraseña (criterios 2 y 3)', () async {
      final mensajes = {
        const CredencialesInvalidas(): 'Correo o contraseña incorrectos',
        const SinAcceso(): 'No tienes acceso a este panel',
        const DemasiadosIntentos(): 'Demasiados intentos. Espera unos minutos e inténtalo de nuevo',
        const SinConexion(): 'No pudimos conectar. Revisa tu conexión e inténtalo de nuevo',
        const ErrorInesperado(): 'Algo salió mal. Inténtalo de nuevo',
      };
      for (final MapEntry(key: fallo, value: mensaje) in mensajes.entries) {
        when(
          () => iniciar(
            correo: any(named: 'correo'),
            contrasena: any(named: 'contrasena'),
          ),
        ).thenAnswer((_) async => Fallo(fallo));
        viewModel
          ..cambiarCorreo('a@ejemplo.test')
          ..cambiarContrasena('x');

        await viewModel.iniciarSesion();

        expect(
          viewModel.estado,
          PanelSinSesion(correo: 'a@ejemplo.test', error: mensaje),
          reason: '$fallo',
        );
      }
      verifyNever(() => listar(any()));
    });

    test('mientras entra, un segundo intento se ignora', () async {
      final respuesta = Completer<Result<SesionFamilia>>();
      when(
        () => iniciar(
          correo: any(named: 'correo'),
          contrasena: any(named: 'contrasena'),
        ),
      ).thenAnswer((_) => respuesta.future);

      final primero = viewModel.iniciarSesion();
      final segundo = viewModel.iniciarSesion();
      respuesta.complete(const Exito(sesion));
      await Future.wait([primero, segundo]);

      verify(
        () => iniciar(
          correo: any(named: 'correo'),
          contrasena: any(named: 'contrasena'),
        ),
      ).called(1);
    });

    test('si no se pueden cargar las solicitudes muestra el error y se puede reintentar', () async {
      when(() => listar(sesion)).thenAnswer((_) async => const Fallo(SinConexion()));
      await viewModel.iniciarSesion();
      expect(viewModel.estado, const PanelError('No pudimos cargar las solicitudes'));

      when(() => listar(sesion)).thenAnswer((_) async => Exito(listas()));
      await viewModel.reintentar();
      expect(viewModel.estado, isA<PanelListo>());
    });
  });

  group('confirmación (criterios 5 y 8)', () {
    test('pedir aprobar abre la confirmación con la pregunta; cancelar no cambia nada', () async {
      await entrar();

      viewModel.pedirAprobar(dos);
      final confirmacion = (viewModel.estado as PanelListo).confirmacion!;
      expect(confirmacion.accion, AccionPanel.aprobar);
      expect(
        confirmacion.pregunta,
        '¿Aprobar la reserva de Huésped Dos en Casa del Árbol del 12/01/2027 al 17/01/2027?',
      );

      viewModel.cancelar();
      expect((viewModel.estado as PanelListo).confirmacion, isNull);
      verifyZeroInteractions(aprobar);
    });

    test('pedir rechazar tiene su propia pregunta', () async {
      await entrar();

      viewModel.pedirRechazar(dos);

      expect(
        (viewModel.estado as PanelListo).confirmacion!.pregunta,
        '¿Rechazar la solicitud de Huésped Dos en Casa del Árbol del 12/01/2027 al 17/01/2027?',
      );
    });
  });

  group('aprobar y rechazar', () {
    test('al confirmar la aprobación, aprueba, recarga y avisa (criterio 6)', () async {
      await entrar();
      when(() => aprobar(sesion, dos)).thenAnswer((_) async => const Exito(null));
      when(() => listar(sesion)).thenAnswer(
        (_) async => Exito(
          listas(
            pendientes: [],
            aprobadas: [reserva('r2', 'Huésped Dos', estado: EstadoReserva.aprobada)],
          ),
        ),
      );

      viewModel.pedirAprobar(dos);
      await viewModel.confirmar();

      final listo = viewModel.estado as PanelListo;
      expect(listo.pendientes, isEmpty);
      expect(listo.aprobadas.single.solicitud.nombre, 'Huésped Dos');
      expect(listo.confirmacion, isNull);
      expect(listo.aviso, 'Reserva de Huésped Dos aprobada');
      expect(listo.procesando, isFalse);
    });

    test('con noches ocupadas muestra cuáles y la solicitud sigue pendiente (criterio 7)', () async {
      await entrar();
      when(
        () => aprobar(sesion, dos),
      ).thenAnswer((_) async => Fallo(NochesOcupadas({f('2027-01-14'), f('2027-01-12'), f('2027-01-13')})));

      viewModel.pedirAprobar(dos);
      await viewModel.confirmar();

      final listo = viewModel.estado as PanelListo;
      expect(
        listo.aviso,
        'No se puede aprobar: 12/01/2027, 13/01/2027 y 14/01/2027 ya están ocupadas en Casa del Árbol',
      );
      expect(listo.pendientes, [dos]);
    });

    test('el mensaje de conflicto se adapta a una noche o a noches desconocidas', () async {
      await entrar();
      when(() => aprobar(sesion, dos)).thenAnswer((_) async => Fallo(NochesOcupadas({f('2027-01-12')})));
      viewModel.pedirAprobar(dos);
      await viewModel.confirmar();
      expect(
        (viewModel.estado as PanelListo).aviso,
        'No se puede aprobar: 12/01/2027 ya está ocupada en Casa del Árbol',
      );

      when(() => aprobar(sesion, dos)).thenAnswer((_) async => const Fallo(NochesOcupadas({})));
      viewModel.pedirAprobar(dos);
      await viewModel.confirmar();
      expect(
        (viewModel.estado as PanelListo).aviso,
        'No se puede aprobar: algunas de esas noches ya están ocupadas en Casa del Árbol',
      );
    });

    test('al confirmar el rechazo, rechaza y avisa (criterio 8)', () async {
      await entrar();
      when(() => rechazar(sesion, dos)).thenAnswer((_) async => const Exito(null));

      viewModel.pedirRechazar(dos);
      await viewModel.confirmar();

      verify(() => rechazar(sesion, dos)).called(1);
      expect((viewModel.estado as PanelListo).aviso, 'Solicitud de Huésped Dos rechazada');
    });

    test('mientras procesa, confirmar otra vez se ignora', () async {
      await entrar();
      final respuesta = Completer<Result<void>>();
      when(() => aprobar(sesion, dos)).thenAnswer((_) => respuesta.future);

      viewModel.pedirAprobar(dos);
      final primero = viewModel.confirmar();
      expect((viewModel.estado as PanelListo).procesando, isTrue);
      final segundo = viewModel.confirmar();
      respuesta.complete(const Exito(null));
      await Future.wait([primero, segundo]);

      verify(() => aprobar(sesion, dos)).called(1);
    });

    test('otro error al guardar deja la solicitud y avisa', () async {
      await entrar();
      when(() => aprobar(sesion, dos)).thenAnswer((_) async => const Fallo(SinConexion()));

      viewModel.pedirAprobar(dos);
      await viewModel.confirmar();

      final listo = viewModel.estado as PanelListo;
      expect(listo.aviso, 'No pudimos guardar el cambio. Inténtalo de nuevo');
      expect(listo.confirmacion, isNull);
    });

    test('si la sesión expiró, vuelve al inicio de sesión con un aviso', () async {
      await entrar();
      when(() => aprobar(sesion, dos)).thenAnswer((_) async => const Fallo(SesionExpirada()));

      viewModel.pedirAprobar(dos);
      await viewModel.confirmar();

      expect(viewModel.estado, const PanelSinSesion(error: 'Tu sesión expiró. Vuelve a iniciar sesión'));
    });
  });

  test('cerrar sesión vuelve al inicio sin solicitudes ni contraseña (criterio 9)', () async {
    await entrar();

    viewModel.cerrarSesion();

    expect(viewModel.estado, const PanelSinSesion());
    expect(viewModel.contrasena, isEmpty);
  });
}
