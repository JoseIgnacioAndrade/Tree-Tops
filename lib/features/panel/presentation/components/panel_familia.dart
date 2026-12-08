import 'package:jaspr/jaspr.dart';
import 'package:universal_web/web.dart' as web;

import '../../../../app/di_cliente.dart';
import '../../../reservas/presentation/cabanas_reservables_json.dart';
import '../../domain/usecases/aprobar_solicitud.dart';
import '../../domain/usecases/iniciar_sesion_familia.dart';
import '../../domain/usecases/listar_solicitudes.dart';
import '../../domain/usecases/rechazar_solicitud.dart';
import '../panel_view_model.dart';
import 'panel_familia_view.dart';

/// Panel de la familia interactivo (`@client`).
///
/// Solo conecta el [PanelViewModel] con la [PanelFamiliaView] y mueve el foco:
/// al abrir la confirmación va a "Cancelar"; al cancelarla vuelve al botón que
/// la abrió; al volver al inicio de sesión va al correo. [cabanasJson] trae
/// los nombres de las cabañas (ver `cabanasReservablesAJson`).
@client
class PanelFamilia extends StatefulComponent {
  const PanelFamilia({required this.cabanasJson, super.key});

  final String cabanasJson;

  @override
  State<PanelFamilia> createState() => _PanelFamiliaState();
}

class _PanelFamiliaState extends State<PanelFamilia> {
  PanelViewModel? _viewModel;
  String? _idQueAbrioConfirmacion;
  late final Map<String, String> _nombres = {
    for (final c in cabanasReservablesDesdeJson(component.cabanasJson)) c.id: c.nombre,
  };

  String _nombreCabana(String id) => _nombres[id] ?? id;

  @override
  void initState() {
    super.initState();
    // En el pre-render (servidor) solo se dibuja el inicio de sesión vacío.
    if (!kIsWeb) return;
    final viewModel = PanelViewModel(
      iniciarSesion: slCliente<IniciarSesionFamilia>(),
      listar: slCliente<ListarSolicitudes>(),
      aprobar: slCliente<AprobarSolicitud>(),
      rechazar: slCliente<RechazarSolicitud>(),
      nombreCabana: _nombreCabana,
    );
    var anterior = viewModel.estado;
    viewModel.alCambiar = () {
      final actual = viewModel.estado;
      setState(() {});
      _moverFoco(anterior, actual);
      anterior = actual;
    };
    _viewModel = viewModel;
  }

  void _moverFoco(EstadoPanel anterior, EstadoPanel actual) {
    final confirmacionAntes = anterior is PanelListo ? anterior.confirmacion : null;
    final confirmacionAhora = actual is PanelListo ? actual.confirmacion : null;
    if (confirmacionAntes == null && confirmacionAhora != null) {
      _idQueAbrioConfirmacion = PanelFamiliaView.idBoton(confirmacionAhora.accion, confirmacionAhora.reserva);
      _enfocar(PanelFamiliaView.idCancelar);
    } else if (confirmacionAntes != null &&
        confirmacionAhora == null &&
        actual is PanelListo &&
        anterior is PanelListo &&
        !anterior.procesando) {
      final id = _idQueAbrioConfirmacion;
      if (id != null) _enfocar(id);
    } else if (anterior is! PanelSinSesion && actual is PanelSinSesion) {
      _enfocar(PanelFamiliaView.idCorreo);
    }
  }

  /// Da el foco a [id] después de que Jaspr actualice el DOM (lo hace en un microtask).
  void _enfocar(String id) {
    Future(() => (web.document.getElementById(id) as web.HTMLElement?)?.focus());
  }

  @override
  Component build(BuildContext context) {
    final viewModel = _viewModel;
    return PanelFamiliaView(
      estado: viewModel?.estado ?? const PanelSinSesion(),
      contrasena: viewModel?.contrasena ?? '',
      nombreCabana: _nombreCabana,
      acciones: AccionesPanel(
        cambiarCorreo: (correo) => viewModel?.cambiarCorreo(correo),
        cambiarContrasena: (contrasena) => viewModel?.cambiarContrasena(contrasena),
        iniciarSesion: () => viewModel?.iniciarSesion(),
        reintentar: () => viewModel?.reintentar(),
        cerrarSesion: () => viewModel?.cerrarSesion(),
        pedirAprobar: (reserva) => viewModel?.pedirAprobar(reserva),
        pedirRechazar: (reserva) => viewModel?.pedirRechazar(reserva),
        confirmar: () => viewModel?.confirmar(),
        cancelar: () => viewModel?.cancelar(),
      ),
    );
  }
}
