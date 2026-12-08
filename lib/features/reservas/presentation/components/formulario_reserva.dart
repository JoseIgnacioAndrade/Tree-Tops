import 'package:jaspr/jaspr.dart';
import 'package:universal_web/web.dart' as web;

import '../../../../app/di_cliente.dart';
import '../../../../core/data/generador_ids.dart';
import '../../../../core/domain/reloj.dart';
import '../../domain/entities/parametros_reserva.dart';
import '../../domain/usecases/solicitar_reserva.dart';
import '../cabanas_reservables_json.dart';
import '../formulario_reserva_view_model.dart';
import 'formulario_reserva_view.dart';

/// Formulario de reserva interactivo (`@client`).
///
/// Solo conecta el [FormularioReservaViewModel] con la [FormularioReservaView]
/// y maneja lo que depende del navegador: leer `?cabana=&llegada=&salida=` y
/// mover el foco. [cabanasJson] es un texto porque Jaspr serializa los
/// parámetros de un `@client` en el HTML.
@client
class FormularioReserva extends StatefulComponent {
  const FormularioReserva({required this.cabanasJson, super.key});

  final String cabanasJson;

  @override
  State<FormularioReserva> createState() => _FormularioReservaState();
}

class _FormularioReservaState extends State<FormularioReserva> {
  FormularioReservaViewModel? _viewModel;

  @override
  void initState() {
    super.initState();
    // En el pre-render (servidor) no hay URL ni red: se dibuja "Cargando…".
    if (!kIsWeb) return;
    final parametros = Uri.parse(web.window.location.href).queryParameters;
    final viewModel = FormularioReservaViewModel(
      solicitar: slCliente<SolicitarReserva>(),
      reloj: slCliente<Reloj>(),
      generarId: generarIdAleatorio,
      cabanas: cabanasReservablesDesdeJson(component.cabanasJson),
      parametros: ParametrosReserva(
        cabana: parametros['cabana'],
        llegada: parametros['llegada'],
        salida: parametros['salida'],
      ),
    );
    viewModel
      ..alCambiar = () {
        setState(() {});
        if (viewModel.estado is FormularioEnviado) _enfocar(FormularioReservaView.idConfirmacion);
      }
      ..alPedirFoco = (campo) => _enfocar(FormularioReservaView.idCampo(campo));
    _viewModel = viewModel;
  }

  /// Da el foco a [id] después de que Jaspr actualice el DOM (lo hace en un microtask).
  void _enfocar(String id) {
    Future(() => (web.document.getElementById(id) as web.HTMLElement?)?.focus());
  }

  @override
  Component build(BuildContext context) {
    final viewModel = _viewModel;
    return FormularioReservaView(
      estado: viewModel?.estado ?? const FormularioCargando(),
      alCambiar: (campo, valor) => viewModel?.cambiar(campo, valor),
      alEnviar: () => viewModel?.enviar(),
    );
  }
}
