import '../../../core/domain/fallos.dart';
import '../../../core/domain/reloj.dart';
import '../../../core/domain/result.dart';
import '../domain/entities/cabana_reservable.dart';
import '../domain/entities/datos_solicitud.dart';
import '../domain/entities/parametros_reserva.dart';
import '../domain/entities/solicitud_reserva.dart';
import '../domain/usecases/solicitar_reserva.dart';

/// Aviso general del formulario después de un envío fallido.
enum AvisoEnvio {
  /// Criterio 7: sin conexión o error del servidor.
  noSeEnvio('No pudimos enviar tu solicitud. Inténtalo de nuevo'),

  /// Criterio 8: las noches se ocuparon mientras el huésped llenaba el formulario.
  fechasNoDisponibles('Esas fechas ya no están disponibles');

  const AvisoEnvio(this.mensaje);

  final String mensaje;
}

/// Estado del formulario de reserva (MVVM: la vista solo lo dibuja).
sealed class EstadoFormulario {
  const EstadoFormulario();
}

/// Antes de que el navegador lea los parámetros (pre-render en el servidor).
final class FormularioCargando extends EstadoFormulario {
  const FormularioCargando();
}

/// Criterio 9: faltan la cabaña o las fechas, o no son válidas.
final class FormularioSinParametros extends EstadoFormulario {
  const FormularioSinParametros();
}

final class FormularioEditando extends EstadoFormulario {
  const FormularioEditando({
    required this.estadia,
    required this.datos,
    this.errores = const {},
    this.enviando = false,
    this.aviso,
  });

  final EstadiaElegida estadia;
  final DatosSolicitud datos;

  /// Campo → mensaje para mostrar junto a ese campo.
  final Map<CampoReserva, String> errores;

  /// Mientras es `true`, el botón dice "Enviando…" y está desactivado (criterio 6).
  final bool enviando;
  final AvisoEnvio? aviso;

  /// Destino de "Elegir otras fechas" (criterio 8).
  String get urlOtrasFechas => '/cabanas/${estadia.cabana.id}#disponibilidad';

  FormularioEditando copiar({
    DatosSolicitud? datos,
    Map<CampoReserva, String>? errores,
    bool? enviando,
    AvisoEnvio? Function()? aviso,
  }) => FormularioEditando(
    estadia: estadia,
    datos: datos ?? this.datos,
    errores: errores ?? this.errores,
    enviando: enviando ?? this.enviando,
    aviso: aviso == null ? this.aviso : aviso(),
  );
}

/// Criterio 5: la solicitud quedó guardada como pendiente.
final class FormularioEnviado extends EstadoFormulario {
  const FormularioEnviado({required this.estadia, required this.solicitud});

  final EstadiaElegida estadia;
  final SolicitudReserva solicitud;
}

/// ViewModel del formulario de reserva. Dart puro: no conoce Jaspr ni el navegador.
class FormularioReservaViewModel {
  FormularioReservaViewModel({
    required SolicitarReserva solicitar,
    required Reloj reloj,
    required String Function() generarId,
    required List<CabanaReservable> cabanas,
    required ParametrosReserva parametros,
  }) : _solicitar = solicitar,
       // Un solo id por formulario: reintentar o hacer doble clic nunca duplica la solicitud.
       _id = generarId() {
    final estadia = parametros.interpretar(cabanas, hoy: reloj.hoy());
    _estado = estadia == null
        ? const FormularioSinParametros()
        : FormularioEditando(estadia: estadia, datos: const DatosSolicitud());
  }

  final SolicitarReserva _solicitar;
  final String _id;

  late EstadoFormulario _estado;
  EstadoFormulario get estado => _estado;

  /// Se llama cada vez que cambia [estado].
  void Function()? alCambiar;

  /// Se llama después de un envío inválido con el primer campo con error,
  /// para que la vista le dé el foco (criterio 2).
  void Function(CampoReserva campo)? alPedirFoco;

  void cambiar(CampoReserva campo, String valor) {
    final estado = _estado;
    if (estado is! FormularioEditando) return;
    _publicar(
      estado.copiar(
        datos: estado.datos.con(campo, valor),
        errores: {...estado.errores}..remove(campo),
      ),
    );
  }

  Future<void> enviar() async {
    final estado = _estado;
    if (estado is! FormularioEditando || estado.enviando) return;
    _publicar(estado.copiar(enviando: true));

    final resultado = await _solicitar(id: _id, estadia: estado.estadia, datos: estado.datos);

    // Lo escrito mientras se enviaba se conserva.
    final actual = _estado as FormularioEditando;
    switch (resultado) {
      case Exito(valor: final solicitud):
        _publicar(FormularioEnviado(estadia: estado.estadia, solicitud: solicitud));
      case Fallo(error: DatosInvalidos(:final errores)):
        final porCampo = {
          for (final campo in CampoReserva.values)
            if (errores[campo] case final mensaje?) campo: mensaje,
        };
        _publicar(actual.copiar(errores: porCampo, enviando: false, aviso: () => null));
        if (porCampo.isNotEmpty) alPedirFoco?.call(porCampo.keys.first);
      case Fallo(error: FechasNoDisponibles()):
        _publicar(actual.copiar(enviando: false, aviso: () => AvisoEnvio.fechasNoDisponibles));
      case Fallo():
        _publicar(actual.copiar(enviando: false, aviso: () => AvisoEnvio.noSeEnvio));
    }
  }

  void _publicar(EstadoFormulario estado) {
    _estado = estado;
    alCambiar?.call();
  }
}
