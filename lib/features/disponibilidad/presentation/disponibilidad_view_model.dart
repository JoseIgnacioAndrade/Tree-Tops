import '../../../core/domain/fecha.dart';
import '../../../core/domain/mes.dart';
import '../../../core/domain/reloj.dart';
import '../../../core/domain/result.dart';
import '../domain/entities/seleccion.dart';
import '../domain/usecases/consultar_disponibilidad.dart';
import '../domain/usecases/evaluar_seleccion.dart';

/// Estado del calendario de disponibilidad (MVVM: la vista solo lo dibuja).
sealed class EstadoCalendario {
  const EstadoCalendario();
}

final class CalendarioCargando extends EstadoCalendario {
  const CalendarioCargando();
}

final class CalendarioError extends EstadoCalendario {
  const CalendarioError(this.mensaje);

  final String mensaje;
}

final class CalendarioListo extends EstadoCalendario {
  const CalendarioListo({
    required this.mes,
    required this.hoy,
    required this.seleccion,
    required this.evaluacion,
    required this.puedeIrAnterior,
    required this.puedeIrSiguiente,
    required this.urlReserva,
    required Set<Fecha> ocupadas,
    this.conAirbnb = false,
    this.urlAirbnb,
  }) : _ocupadas = ocupadas;

  final Mes mes;
  final Fecha hoy;
  final Seleccion seleccion;
  final EstadoSeleccion evaluacion;
  final bool puedeIrAnterior;
  final bool puedeIrSiguiente;

  /// Destino de "Continuar con la reserva"; `null` si la selección no es válida.
  final String? urlReserva;

  /// La cabaña se reserva en Airbnb (spec 008): el botón principal va allá.
  final bool conAirbnb;

  /// Página de Airbnb con `check_in` y `check_out`; `null` si la selección no es válida.
  final String? urlAirbnb;
  final Set<Fecha> _ocupadas;

  bool estaOcupada(Fecha dia) => _ocupadas.contains(dia);

  bool esPasado(Fecha dia) => dia < hoy;

  bool estaSeleccionado(Fecha dia) {
    final llegada = seleccion.llegada;
    if (llegada == null) return false;
    final salida = seleccion.salida;
    if (salida == null) return dia == llegada;
    return dia >= llegada && dia <= salida;
  }
}

/// ViewModel del calendario. Dart puro: no conoce Jaspr ni el navegador.
class DisponibilidadViewModel {
  DisponibilidadViewModel({
    required ConsultarDisponibilidad consultar,
    required Reloj reloj,
    required this.cabanaId,
    required this.estadiaMinimaNoches,
    required this.mesesHaciaAdelante,
    this.enlaceAirbnb,
    EvaluarSeleccion evaluar = const EvaluarSeleccion(),
  }) : _consultar = consultar,
       _evaluar = evaluar,
       _hoy = reloj.hoy() {
    _mes = Mes.de(_hoy);
  }

  static const mensajeError = 'No pudimos cargar la disponibilidad';

  final ConsultarDisponibilidad _consultar;
  final EvaluarSeleccion _evaluar;
  final String cabanaId;
  final int estadiaMinimaNoches;
  final int mesesHaciaAdelante;

  /// Página pública de la cabaña en Airbnb (spec 008); `null` si no tiene.
  final String? enlaceAirbnb;
  final Fecha _hoy;

  late Mes _mes;
  Seleccion _seleccion = const Seleccion.vacia();
  final Map<Mes, Set<Fecha>> _ocupadasPorMes = {};

  EstadoCalendario _estado = const CalendarioCargando();
  EstadoCalendario get estado => _estado;

  /// Se llama cada vez que cambia [estado].
  void Function()? alCambiar;

  Mes get _primerMes => Mes.de(_hoy);

  Future<void> iniciar() => _mostrarMes(_mes);

  Future<void> reintentar() => _mostrarMes(_mes);

  Future<void> mesSiguiente() async {
    if (_primerMes.mesesHasta(_mes) >= mesesHaciaAdelante) return;
    await _mostrarMes(_mes.siguiente());
  }

  Future<void> mesAnterior() async {
    if (_primerMes.mesesHasta(_mes) <= 0) return;
    await _mostrarMes(_mes.anterior());
  }

  Future<void> elegirDia(Fecha dia) async {
    if (dia < _hoy) return;
    _seleccion = _seleccion.elegir(dia);
    final salida = _seleccion.salida;
    if (salida != null) {
      // Un rango puede cruzar meses: hacen falta las noches ocupadas de todos.
      for (var mes = Mes.de(_seleccion.llegada!); mes.mesesHasta(Mes.de(salida)) >= 0; mes = mes.siguiente()) {
        if (!await _cargar(mes)) return _cambiar(const CalendarioError(mensajeError));
      }
    }
    _publicarListo();
  }

  Future<void> _mostrarMes(Mes mes) async {
    _mes = mes;
    if (!_ocupadasPorMes.containsKey(mes)) _cambiar(const CalendarioCargando());
    if (!await _cargar(mes)) return _cambiar(const CalendarioError(mensajeError));
    _publicarListo();
  }

  /// Carga las noches ocupadas de [mes] si aún no están. `false` si falla.
  Future<bool> _cargar(Mes mes) async {
    if (_ocupadasPorMes.containsKey(mes)) return true;
    switch (await _consultar(cabanaId, mes)) {
      case Exito(:final valor):
        _ocupadasPorMes[mes] = valor;
        return true;
      case Fallo():
        return false;
    }
  }

  void _publicarListo() {
    final ocupadas = {for (final noches in _ocupadasPorMes.values) ...noches};
    final evaluacion = _evaluar(_seleccion, ocupadas: ocupadas, estadiaMinimaNoches: estadiaMinimaNoches);
    final desde = _primerMes.mesesHasta(_mes);
    _cambiar(
      CalendarioListo(
        mes: _mes,
        hoy: _hoy,
        seleccion: _seleccion,
        evaluacion: evaluacion,
        puedeIrAnterior: desde > 0,
        puedeIrSiguiente: desde < mesesHaciaAdelante,
        urlReserva: switch (evaluacion) {
          Valida(:final rango) => '/reservar?cabana=$cabanaId&llegada=${rango.llegada}&salida=${rango.salida}',
          _ => null,
        },
        conAirbnb: enlaceAirbnb != null,
        urlAirbnb: switch ((evaluacion, enlaceAirbnb)) {
          (Valida(:final rango), final String enlace) => _conFechas(enlace, rango.llegada, rango.salida),
          _ => null,
        },
        ocupadas: ocupadas,
      ),
    );
  }

  /// Agrega las fechas que Airbnb entiende, conservando los parámetros que ya tenga el enlace.
  static String _conFechas(String enlace, Fecha llegada, Fecha salida) {
    final uri = Uri.parse(enlace);
    return uri
        .replace(queryParameters: {...uri.queryParameters, 'check_in': '$llegada', 'check_out': '$salida'})
        .toString();
  }

  void _cambiar(EstadoCalendario nuevo) {
    _estado = nuevo;
    alCambiar?.call();
  }
}
