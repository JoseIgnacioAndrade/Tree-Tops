import 'package:test/test.dart';
import 'package:tree_tops_web/core/domain/fallos.dart';
import 'package:tree_tops_web/core/domain/fecha.dart';
import 'package:tree_tops_web/core/domain/result.dart';
import 'package:tree_tops_web/features/sincronizacion/domain/entities/origen_noche.dart';
import 'package:tree_tops_web/features/sincronizacion/domain/entities/resumen_sincronizacion.dart';
import 'package:tree_tops_web/features/sincronizacion/domain/repositories/calendario_externo_repository.dart';
import 'package:tree_tops_web/features/sincronizacion/domain/repositories/ocupacion_repository.dart';
import 'package:tree_tops_web/features/sincronizacion/domain/usecases/sincronizar_calendario_externo.dart';

class CalendarioFalso implements CalendarioExternoRepository {
  Result<Set<Fecha>> respuesta = const Exito({});

  @override
  Future<Result<Set<Fecha>>> nochesBloqueadas(String cabanaId) async => respuesta;
}

class OcupacionFalsa implements OcupacionRepository {
  Map<Fecha, OrigenNoche> guardadas = {};
  FalloApp? falloAlLeer;
  FalloApp? falloAlAplicar;
  final aplicadas = <({String cabanaId, Set<Fecha> agregar, Set<Fecha> quitar})>[];

  @override
  Future<Result<Map<Fecha, OrigenNoche>>> noches(String cabanaId) async =>
      falloAlLeer == null ? Exito(Map.of(guardadas)) : Fallo(falloAlLeer!);

  @override
  Future<Result<void>> aplicar(String cabanaId, {required Set<Fecha> agregar, required Set<Fecha> quitar}) async {
    if (falloAlAplicar != null) return Fallo(falloAlAplicar!);
    aplicadas.add((cabanaId: cabanaId, agregar: agregar, quitar: quitar));
    for (final f in quitar) {
      guardadas.remove(f);
    }
    for (final f in agregar) {
      guardadas[f] = OrigenNoche.airbnb;
    }
    return const Exito(null);
  }
}

Fecha f(String iso) => Fecha.parse(iso);
Set<Fecha> fs(List<String> isos) => {for (final iso in isos) f(iso)};

void main() {
  final hoy = f('2027-01-05');
  late CalendarioFalso calendario;
  late OcupacionFalsa ocupacion;
  late SincronizarCalendarioExterno sincronizar;

  setUp(() {
    calendario = CalendarioFalso();
    ocupacion = OcupacionFalsa();
    sincronizar = SincronizarCalendarioExterno(calendario, ocupacion);
  });

  test('agrega las noches nuevas de Airbnb y devuelve el resumen', () async {
    calendario.respuesta = Exito(fs(['2027-01-20', '2027-01-21']));

    final resultado = await sincronizar('cabana-ilalo', hoy: hoy);

    expect((resultado as Exito).valor, const ResumenSincronizacion('cabana-ilalo', agregadas: 2, liberadas: 0));
    expect(ocupacion.aplicadas.single.agregar, fs(['2027-01-20', '2027-01-21']));
    expect(ocupacion.aplicadas.single.quitar, isEmpty);
  });

  test('es idempotente: la segunda vez no escribe nada', () async {
    calendario.respuesta = Exito(fs(['2027-01-20']));
    await sincronizar('cabana-ilalo', hoy: hoy);

    final segunda = await sincronizar('cabana-ilalo', hoy: hoy);

    expect((segunda as Exito).valor, const ResumenSincronizacion('cabana-ilalo', agregadas: 0, liberadas: 0));
    expect(ocupacion.aplicadas, hasLength(1));
  });

  test('libera las noches de Airbnb que ya no están en su calendario', () async {
    ocupacion.guardadas = {f('2027-01-20'): OrigenNoche.airbnb, f('2027-01-21'): OrigenNoche.airbnb};
    calendario.respuesta = Exito(fs(['2027-01-21']));

    final resultado = await sincronizar('cabana-ilalo', hoy: hoy);

    expect((resultado as Exito).valor, const ResumenSincronizacion('cabana-ilalo', agregadas: 0, liberadas: 1));
    expect(ocupacion.aplicadas.single.quitar, fs(['2027-01-20']));
  });

  test('nunca toca las noches de la web: ni las agrega ni las libera', () async {
    ocupacion.guardadas = {f('2027-01-10'): OrigenNoche.web, f('2027-01-13'): OrigenNoche.web};
    calendario.respuesta = Exito(fs(['2027-01-13', '2027-01-14']));

    await sincronizar('casa-del-arbol', hoy: hoy);

    expect(ocupacion.aplicadas.single.agregar, fs(['2027-01-14']));
    expect(ocupacion.aplicadas.single.quitar, isEmpty);
    expect(ocupacion.guardadas[f('2027-01-10')], OrigenNoche.web);
    expect(ocupacion.guardadas[f('2027-01-13')], OrigenNoche.web);
  });

  test('no toca noches pasadas: ni las agrega ni las libera', () async {
    ocupacion.guardadas = {f('2027-01-01'): OrigenNoche.airbnb};
    calendario.respuesta = Exito(fs(['2027-01-02', '2027-01-04', '2027-01-05']));

    await sincronizar('cabana-ilalo', hoy: hoy);

    expect(ocupacion.aplicadas.single.agregar, fs(['2027-01-05']));
    expect(ocupacion.aplicadas.single.quitar, isEmpty);
  });

  test('solo agrega noches hasta 18 meses (548 días) desde hoy', () async {
    final ultima = f('2027-01-05');
    var limite = ultima;
    for (var i = 0; i < SincronizarCalendarioExterno.diasHaciaAdelante; i++) {
      limite = limite.siguiente();
    }
    calendario.respuesta = Exito({limite, limite.siguiente()});
    ocupacion.guardadas = {limite.siguiente(): OrigenNoche.airbnb};

    await sincronizar('cabana-ilalo', hoy: hoy);

    expect(SincronizarCalendarioExterno.diasHaciaAdelante, 548);
    expect(ocupacion.aplicadas, isEmpty, reason: 'ni agrega ni libera fuera del rango');
  });

  test('si Airbnb falla, no cambia nada y devuelve el fallo', () async {
    ocupacion.guardadas = {f('2027-01-20'): OrigenNoche.airbnb};
    calendario.respuesta = const Fallo(SinConexion());

    final resultado = await sincronizar('casa-de-piedra', hoy: hoy);

    expect((resultado as Fallo).error, isA<SinConexion>());
    expect(ocupacion.aplicadas, isEmpty);
  });

  test('si falla leer o escribir en Firestore, devuelve el fallo', () async {
    calendario.respuesta = Exito(fs(['2027-01-20']));
    ocupacion.falloAlLeer = const ErrorInesperado('leer');
    expect((await sincronizar('cabana-ilalo', hoy: hoy) as Fallo).error, isA<ErrorInesperado>());

    ocupacion
      ..falloAlLeer = null
      ..falloAlAplicar = const SinConexion();
    expect((await sincronizar('cabana-ilalo', hoy: hoy) as Fallo).error, isA<SinConexion>());
  });
}
