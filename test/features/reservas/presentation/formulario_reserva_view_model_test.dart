import 'dart:async';

import 'package:mocktail/mocktail.dart';
import 'package:test/test.dart';
import 'package:tree_tops_web/core/domain/fallos.dart';
import 'package:tree_tops_web/core/domain/fecha.dart';
import 'package:tree_tops_web/core/domain/reloj.dart';
import 'package:tree_tops_web/core/domain/result.dart';
import 'package:tree_tops_web/features/cabanas/domain/entities/precio_estadia.dart';
import 'package:tree_tops_web/features/reservas/domain/entities/cabana_reservable.dart';
import 'package:tree_tops_web/features/reservas/domain/entities/datos_solicitud.dart';
import 'package:tree_tops_web/features/reservas/domain/entities/parametros_reserva.dart';
import 'package:tree_tops_web/features/reservas/domain/entities/solicitud_reserva.dart';
import 'package:tree_tops_web/features/reservas/domain/usecases/solicitar_reserva.dart';
import 'package:tree_tops_web/features/reservas/presentation/formulario_reserva_view_model.dart';

class _SolicitarMock extends Mock implements SolicitarReserva {}

class _RelojFijo implements Reloj {
  const _RelojFijo(this._hoy);

  final Fecha _hoy;

  @override
  Fecha hoy() => _hoy;
}

final casaDelArbol = CabanaReservable(
  id: 'casa-del-arbol',
  nombre: 'Casa del Árbol',
  capacidad: 4,
  precio: PrecioEstadia(dolares: 405, noches: 5),
  estadiaMinimaNoches: 5,
);

const _parametrosValidos = ParametrosReserva(cabana: 'casa-del-arbol', llegada: '2027-01-20', salida: '2027-01-25');

void main() {
  late _SolicitarMock solicitar;
  late int ids;

  setUpAll(() {
    registerFallbackValue(const DatosSolicitud());
    registerFallbackValue(
      _parametrosValidos.interpretar([casaDelArbol], hoy: Fecha(2027, 1, 5))!,
    );
  });

  setUp(() {
    solicitar = _SolicitarMock();
    ids = 0;
  });

  FormularioReservaViewModel crear([ParametrosReserva parametros = _parametrosValidos]) => FormularioReservaViewModel(
    solicitar: solicitar,
    reloj: _RelojFijo(Fecha(2027, 1, 5)),
    generarId: () => 'id-${++ids}',
    cabanas: [casaDelArbol],
    parametros: parametros,
  );

  void responder(Future<Result<SolicitudReserva>> Function() respuesta) {
    when(
      () => solicitar(
        id: any(named: 'id'),
        estadia: any(named: 'estadia'),
        datos: any(named: 'datos'),
      ),
    ).thenAnswer((_) => respuesta());
  }

  SolicitudReserva solicitudDe(Invocation invocacion) {
    final estadia = invocacion.namedArguments[#estadia] as EstadiaElegida;
    return SolicitudReserva(
      id: invocacion.namedArguments[#id] as String,
      cabanaId: estadia.cabana.id,
      rango: estadia.rango,
      huespedes: 2,
      nombre: 'Huésped Ficticio',
      correo: 'huesped@ejemplo.test',
      telefono: '',
      mensaje: '',
    );
  }

  test('sin parámetros válidos no hay formulario (criterio 9)', () {
    expect(crear(const ParametrosReserva()).estado, isA<FormularioSinParametros>());
  });

  test('con parámetros válidos empieza editando, vacío y sin errores', () {
    final estado = crear().estado as FormularioEditando;

    expect(estado.estadia.cabana, casaDelArbol);
    expect(estado.datos, const DatosSolicitud());
    expect(estado.errores, isEmpty);
    expect(estado.enviando, isFalse);
    expect(estado.aviso, isNull);
  });

  test('cambiar guarda lo escrito y avisa el cambio', () {
    final viewModel = crear();
    var cambios = 0;
    viewModel.alCambiar = () => cambios++;

    viewModel.cambiar(CampoReserva.nombre, 'Ana');

    final estado = viewModel.estado as FormularioEditando;
    expect(estado.datos.nombre, 'Ana');
    expect(cambios, 1);
  });

  test('un envío inválido muestra los errores y pide foco en el primer campo con error (criterio 2)', () async {
    responder(
      () async => const Fallo(
        DatosInvalidos({
          CampoReserva.huespedes: 'Escribe cuántos huéspedes vienen',
          CampoReserva.nombre: 'Escribe tu nombre',
        }),
      ),
    );
    final viewModel = crear();
    CampoReserva? foco;
    viewModel.alPedirFoco = (campo) => foco = campo;

    await viewModel.enviar();

    final estado = viewModel.estado as FormularioEditando;
    expect(estado.errores, {
      CampoReserva.nombre: 'Escribe tu nombre',
      CampoReserva.huespedes: 'Escribe cuántos huéspedes vienen',
    });
    expect(estado.enviando, isFalse);
    expect(foco, CampoReserva.nombre);

    viewModel.cambiar(CampoReserva.nombre, 'Ana');
    expect((viewModel.estado as FormularioEditando).errores.keys, [CampoReserva.huespedes]);
  });

  test('mientras envía, el estado dice enviando y un segundo envío se ignora (criterio 6)', () async {
    final respuesta = Completer<Result<SolicitudReserva>>();
    responder(() => respuesta.future);
    final viewModel = crear();

    final primero = viewModel.enviar();
    final segundo = viewModel.enviar();

    expect((viewModel.estado as FormularioEditando).enviando, isTrue);
    respuesta.complete(const Fallo(SinConexion()));
    await Future.wait([primero, segundo]);
    verify(
      () => solicitar(
        id: any(named: 'id'),
        estadia: any(named: 'estadia'),
        datos: any(named: 'datos'),
      ),
    ).called(1);
  });

  test('un envío correcto muestra la confirmación con la solicitud (criterio 5)', () async {
    when(
      () => solicitar(
        id: any(named: 'id'),
        estadia: any(named: 'estadia'),
        datos: any(named: 'datos'),
      ),
    ).thenAnswer((invocacion) async => Exito(solicitudDe(invocacion)));
    final viewModel = crear();

    viewModel.cambiar(CampoReserva.nombre, 'Huésped Ficticio');
    await viewModel.enviar();

    final estado = viewModel.estado as FormularioEnviado;
    expect(estado.solicitud.id, 'id-1');
    expect(estado.estadia.cabana, casaDelArbol);
    verify(
      () => solicitar(
        id: 'id-1',
        estadia: any(named: 'estadia'),
        datos: const DatosSolicitud(nombre: 'Huésped Ficticio'),
      ),
    ).called(1);

    await viewModel.enviar(); // ya enviada: no hace nada
    verifyNoMoreInteractions(solicitar);
  });

  test('sin conexión: aviso de error, conserva lo escrito y reintenta con el mismo id (criterio 7)', () async {
    responder(() async => const Fallo(SinConexion()));
    final viewModel = crear()..cambiar(CampoReserva.nombre, 'Huésped Ficticio');

    await viewModel.enviar();

    final estado = viewModel.estado as FormularioEditando;
    expect(estado.aviso, AvisoEnvio.noSeEnvio);
    expect(AvisoEnvio.noSeEnvio.mensaje, 'No pudimos enviar tu solicitud. Inténtalo de nuevo');
    expect(estado.datos.nombre, 'Huésped Ficticio');
    expect(estado.enviando, isFalse);

    await viewModel.enviar();
    verify(
      () => solicitar(
        id: 'id-1',
        estadia: any(named: 'estadia'),
        datos: any(named: 'datos'),
      ),
    ).called(2);
  });

  test('un error inesperado también muestra el aviso de reintento', () async {
    responder(() async => const Fallo(ErrorInesperado('403')));
    final viewModel = crear();

    await viewModel.enviar();

    expect((viewModel.estado as FormularioEditando).aviso, AvisoEnvio.noSeEnvio);
  });

  test('fechas ocupadas: aviso y enlace para elegir otras (criterio 8)', () async {
    responder(() async => const Fallo(FechasNoDisponibles()));
    final viewModel = crear();

    await viewModel.enviar();

    final estado = viewModel.estado as FormularioEditando;
    expect(estado.aviso, AvisoEnvio.fechasNoDisponibles);
    expect(AvisoEnvio.fechasNoDisponibles.mensaje, 'Esas fechas ya no están disponibles');
    expect(estado.urlOtrasFechas, '/cabanas/casa-del-arbol#disponibilidad');
  });

  test('cambiar un campo después de un aviso lo conserva hasta el siguiente envío', () async {
    responder(() async => const Fallo(SinConexion()));
    final viewModel = crear();
    await viewModel.enviar();

    viewModel.cambiar(CampoReserva.mensaje, 'Hola');

    expect((viewModel.estado as FormularioEditando).aviso, AvisoEnvio.noSeEnvio);
  });
}
