import 'package:jaspr/jaspr.dart';
import 'package:universal_web/web.dart' as web;

import '../../../../app/di_cliente.dart';
import '../../../../core/domain/reloj.dart';
import '../../domain/usecases/consultar_disponibilidad.dart';
import '../disponibilidad_view_model.dart';
import 'calendario_view.dart';

/// Calendario de disponibilidad interactivo: el único `@client` del sitio.
///
/// Solo conecta el [DisponibilidadViewModel] con la [CalendarioView]. Sus
/// parámetros son simples (texto y números) porque Jaspr los serializa en el
/// HTML para hidratar el componente en el navegador.
@client
class DisponibilidadCalendario extends StatefulComponent {
  const DisponibilidadCalendario({
    required this.cabanaId,
    required this.estadiaMinimaNoches,
    required this.mesesHaciaAdelante,
    this.enlaceAirbnb,
    super.key,
  });

  final String cabanaId;
  final int estadiaMinimaNoches;
  final int mesesHaciaAdelante;

  /// Página pública de la cabaña en Airbnb (spec 008); `null` si no tiene.
  final String? enlaceAirbnb;

  @override
  State<DisponibilidadCalendario> createState() => _DisponibilidadCalendarioState();
}

class _DisponibilidadCalendarioState extends State<DisponibilidadCalendario> {
  DisponibilidadViewModel? _viewModel;

  @override
  void initState() {
    super.initState();
    // En el pre-render (servidor) solo se dibuja "Cargando…": la consulta a
    // Firestore ocurre en el navegador, con las dependencias de di_cliente.dart.
    if (!kIsWeb) return;
    final viewModel = DisponibilidadViewModel(
      consultar: slCliente<ConsultarDisponibilidad>(),
      reloj: slCliente<Reloj>(),
      cabanaId: component.cabanaId,
      estadiaMinimaNoches: component.estadiaMinimaNoches,
      mesesHaciaAdelante: component.mesesHaciaAdelante,
      enlaceAirbnb: component.enlaceAirbnb,
    )..alCambiar = () => setState(() {});
    _viewModel = viewModel;
    viewModel.iniciar();
  }

  @override
  Component build(BuildContext context) {
    final viewModel = _viewModel;
    return CalendarioView(
      estado: viewModel?.estado ?? const CalendarioCargando(),
      alMesAnterior: () => viewModel?.mesAnterior(),
      alMesSiguiente: () => viewModel?.mesSiguiente(),
      alElegirDia: (dia) => viewModel?.elegirDia(dia),
      alReintentar: () => viewModel?.reintentar(),
      alContinuar: (url) => web.window.location.href = url,
    );
  }
}
