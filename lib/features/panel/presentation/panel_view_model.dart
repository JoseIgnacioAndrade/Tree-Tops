import 'package:equatable/equatable.dart';

import '../../../core/domain/fallos.dart';
import '../../../core/domain/fecha.dart';
import '../../../core/domain/result.dart';
import '../../disponibilidad/presentation/formatos_fecha.dart';
import '../domain/entities/reserva_gestionada.dart';
import '../domain/entities/sesion_familia.dart';
import '../domain/usecases/aprobar_solicitud.dart';
import '../domain/usecases/iniciar_sesion_familia.dart';
import '../domain/usecases/listar_solicitudes.dart';
import '../domain/usecases/rechazar_solicitud.dart';

/// Estado del panel de la familia (MVVM: la vista solo lo dibuja).
sealed class EstadoPanel extends Equatable {
  const EstadoPanel();
}

/// Formulario de inicio de sesión (criterios 1, 2, 3 y 9).
final class PanelSinSesion extends EstadoPanel {
  const PanelSinSesion({this.correo = '', this.error, this.entrando = false});

  final String correo;
  final String? error;

  /// Mientras es `true`, el botón dice "Entrando…" y está desactivado.
  final bool entrando;

  @override
  List<Object?> get props => [correo, error, entrando];
}

final class PanelCargando extends EstadoPanel {
  const PanelCargando();

  @override
  List<Object?> get props => [];
}

/// No se pudieron cargar las solicitudes (se puede reintentar).
final class PanelError extends EstadoPanel {
  const PanelError(this.mensaje);

  final String mensaje;

  @override
  List<Object?> get props => [mensaje];
}

enum AccionPanel { aprobar, rechazar }

/// Pregunta de confirmación antes de aprobar o rechazar (control humano, criterios 5 y 8).
class Confirmacion extends Equatable {
  const Confirmacion({required this.accion, required this.reserva, required this.pregunta});

  final AccionPanel accion;
  final ReservaGestionada reserva;
  final String pregunta;

  @override
  List<Object?> get props => [accion, reserva, pregunta];
}

final class PanelListo extends EstadoPanel {
  const PanelListo({
    required this.pendientes,
    required this.aprobadas,
    required this.rechazadas,
    this.confirmacion,
    this.aviso,
    this.procesando = false,
  });

  final List<ReservaGestionada> pendientes;
  final List<ReservaGestionada> aprobadas;
  final List<ReservaGestionada> rechazadas;
  final Confirmacion? confirmacion;

  /// Resultado de la última acción ("Reserva de … aprobada", conflicto, error).
  final String? aviso;

  /// Mientras es `true` se está guardando una decisión: los botones se desactivan.
  final bool procesando;

  PanelListo copiar({
    SolicitudesPanel? listas,
    Confirmacion? Function()? confirmacion,
    String? Function()? aviso,
    bool? procesando,
  }) => PanelListo(
    pendientes: listas?.pendientes ?? pendientes,
    aprobadas: listas?.aprobadas ?? aprobadas,
    rechazadas: listas?.rechazadas ?? rechazadas,
    confirmacion: confirmacion == null ? this.confirmacion : confirmacion(),
    aviso: aviso == null ? this.aviso : aviso(),
    procesando: procesando ?? this.procesando,
  );

  @override
  List<Object?> get props => [pendientes, aprobadas, rechazadas, confirmacion, aviso, procesando];
}

/// ViewModel del panel. Dart puro: no conoce Jaspr ni el navegador.
///
/// La sesión (con su token) vive **solo aquí, en memoria** (spec 005): no se
/// guarda en el navegador, así que al recargar hay que volver a entrar.
class PanelViewModel {
  PanelViewModel({
    required IniciarSesionFamilia iniciarSesion,
    required ListarSolicitudes listar,
    required AprobarSolicitud aprobar,
    required RechazarSolicitud rechazar,
    required String Function(String cabanaId) nombreCabana,
  }) : _iniciarSesion = iniciarSesion,
       _listar = listar,
       _aprobar = aprobar,
       _rechazar = rechazar,
       _nombreCabana = nombreCabana;

  static const mensajeSesionExpirada = 'Tu sesión expiró. Vuelve a iniciar sesión';
  static const mensajeErrorCarga = 'No pudimos cargar las solicitudes';
  static const mensajeErrorGuardar = 'No pudimos guardar el cambio. Inténtalo de nuevo';

  final IniciarSesionFamilia _iniciarSesion;
  final ListarSolicitudes _listar;
  final AprobarSolicitud _aprobar;
  final RechazarSolicitud _rechazar;
  final String Function(String cabanaId) _nombreCabana;

  SesionFamilia? _sesion;
  String _correo = '';
  String _contrasena = '';

  /// Lo escrito en "Contraseña". Se borra después de cada intento.
  String get contrasena => _contrasena;

  EstadoPanel _estado = const PanelSinSesion();
  EstadoPanel get estado => _estado;

  /// Se llama cada vez que cambia [estado].
  void Function()? alCambiar;

  void cambiarCorreo(String correo) {
    _correo = correo;
    if (_estado case final PanelSinSesion sinSesion) {
      _estado = PanelSinSesion(correo: correo, error: sinSesion.error, entrando: sinSesion.entrando);
    }
  }

  void cambiarContrasena(String contrasena) => _contrasena = contrasena;

  Future<void> iniciarSesion() async {
    if (_estado case PanelSinSesion(entrando: true)) return;
    if (_estado is! PanelSinSesion) return;
    _publicar(PanelSinSesion(correo: _correo, entrando: true));

    final resultado = await _iniciarSesion(correo: _correo, contrasena: _contrasena);
    _contrasena = '';
    switch (resultado) {
      case Exito(:final valor):
        _sesion = valor;
        await _cargar();
      case Fallo(:final error):
        _publicar(PanelSinSesion(correo: _correo, error: _mensajeInicio(error)));
    }
  }

  Future<void> reintentar() => _cargar();

  void pedirAprobar(ReservaGestionada reserva) => _pedir(AccionPanel.aprobar, reserva);

  void pedirRechazar(ReservaGestionada reserva) => _pedir(AccionPanel.rechazar, reserva);

  void cancelar() {
    if (_estado case final PanelListo listo when !listo.procesando) {
      _publicar(listo.copiar(confirmacion: () => null));
    }
  }

  Future<void> confirmar() async {
    final estado = _estado;
    final sesion = _sesion;
    if (estado is! PanelListo || estado.procesando || sesion == null) return;
    final confirmacion = estado.confirmacion;
    if (confirmacion == null) return;
    _publicar(estado.copiar(procesando: true));

    final reserva = confirmacion.reserva;
    final nombre = reserva.solicitud.nombre;
    final resultado = switch (confirmacion.accion) {
      AccionPanel.aprobar => await _aprobar(sesion, reserva),
      AccionPanel.rechazar => await _rechazar(sesion, reserva),
    };
    if (resultado case Fallo(error: SesionExpirada())) return _expirar();
    final aviso = switch (resultado) {
      Exito() when confirmacion.accion == AccionPanel.aprobar => 'Reserva de $nombre aprobada',
      Exito() => 'Solicitud de $nombre rechazada',
      Fallo(error: NochesOcupadas(:final noches)) => _mensajeConflicto(reserva, noches),
      Fallo() => mensajeErrorGuardar,
    };

    // Recarga las listas para reflejar lo que hay en la base (también otras decisiones).
    await _cargar(aviso: aviso);
  }

  /// Descarta la sesión: vuelve al inicio sin solicitudes ni contraseña (criterio 9).
  void cerrarSesion() {
    _sesion = null;
    _correo = '';
    _contrasena = '';
    _publicar(const PanelSinSesion());
  }

  void _pedir(AccionPanel accion, ReservaGestionada reserva) {
    final estado = _estado;
    if (estado is! PanelListo || estado.procesando) return;
    _publicar(
      estado.copiar(
        confirmacion: () => Confirmacion(accion: accion, reserva: reserva, pregunta: _pregunta(accion, reserva)),
      ),
    );
  }

  Future<void> _cargar({String? aviso}) async {
    final sesion = _sesion;
    if (sesion == null) return;
    if (_estado is! PanelListo) _publicar(const PanelCargando());

    switch (await _listar(sesion)) {
      case Exito(valor: final listas):
        _publicar(
          PanelListo(
            pendientes: listas.pendientes,
            aprobadas: listas.aprobadas,
            rechazadas: listas.rechazadas,
            aviso: aviso,
          ),
        );
      case Fallo(error: SesionExpirada()):
        _expirar();
      case Fallo():
        final estado = _estado;
        _publicar(
          estado is PanelListo
              ? estado.copiar(confirmacion: () => null, procesando: false, aviso: () => aviso ?? mensajeErrorCarga)
              : const PanelError(mensajeErrorCarga),
        );
    }
  }

  void _expirar() {
    _sesion = null;
    _correo = '';
    _contrasena = '';
    _publicar(const PanelSinSesion(error: mensajeSesionExpirada));
  }

  void _publicar(EstadoPanel estado) {
    _estado = estado;
    alCambiar?.call();
  }

  String _pregunta(AccionPanel accion, ReservaGestionada reserva) {
    final s = reserva.solicitud;
    final cuando =
        'en ${_nombreCabana(s.cabanaId)} del ${textoFechaCorta(s.rango.llegada)} al ${textoFechaCorta(s.rango.salida)}';
    return switch (accion) {
      AccionPanel.aprobar => '¿Aprobar la reserva de ${s.nombre} $cuando?',
      AccionPanel.rechazar => '¿Rechazar la solicitud de ${s.nombre} $cuando?',
    };
  }

  String _mensajeConflicto(ReservaGestionada reserva, Set<Fecha> noches) {
    final cabana = _nombreCabana(reserva.solicitud.cabanaId);
    final fechas = (noches.toList()..sort()).map(textoFechaCorta).toList();
    return switch (fechas) {
      [] => 'No se puede aprobar: algunas de esas noches ya están ocupadas en $cabana',
      [final una] => 'No se puede aprobar: $una ya está ocupada en $cabana',
      [...final primeras, final ultima] =>
        'No se puede aprobar: ${primeras.join(', ')} y $ultima ya están ocupadas en $cabana',
    };
  }

  static String _mensajeInicio(FalloApp fallo) => switch (fallo) {
    CredencialesInvalidas() => 'Correo o contraseña incorrectos',
    SinAcceso() => 'No tienes acceso a este panel',
    DemasiadosIntentos() => 'Demasiados intentos. Espera unos minutos e inténtalo de nuevo',
    SinConexion() => 'No pudimos conectar. Revisa tu conexión e inténtalo de nuevo',
    _ => 'Algo salió mal. Inténtalo de nuevo',
  };
}
