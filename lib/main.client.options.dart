// dart format off
// ignore_for_file: type=lint

// GENERATED FILE, DO NOT MODIFY
// Generated with jaspr_builder

import 'package:jaspr/client.dart';

import 'package:tree_tops_web/features/disponibilidad/presentation/components/disponibilidad_calendario.dart'
    deferred as _disponibilidad_calendario;
import 'package:tree_tops_web/features/panel/presentation/components/panel_familia.dart'
    deferred as _panel_familia;
import 'package:tree_tops_web/features/reservas/presentation/components/formulario_reserva.dart'
    deferred as _formulario_reserva;

/// Default [ClientOptions] for use with your Jaspr project.
///
/// Use this to initialize Jaspr **before** calling [runApp].
///
/// Example:
/// ```dart
/// import 'main.client.options.dart';
///
/// void main() {
///   Jaspr.initializeApp(
///     options: defaultClientOptions,
///   );
///
///   runApp(...);
/// }
/// ```
ClientOptions get defaultClientOptions => ClientOptions(
  clients: {
    'disponibilidad_calendario': ClientLoader(
      (p) => _disponibilidad_calendario.DisponibilidadCalendario(
        cabanaId: p['cabanaId'] as String,
        estadiaMinimaNoches: p['estadiaMinimaNoches'] as int,
        mesesHaciaAdelante: p['mesesHaciaAdelante'] as int,
        enlaceAirbnb: p['enlaceAirbnb'] as String?,
      ),
      loader: _disponibilidad_calendario.loadLibrary,
    ),
    'panel_familia': ClientLoader(
      (p) =>
          _panel_familia.PanelFamilia(cabanasJson: p['cabanasJson'] as String),
      loader: _panel_familia.loadLibrary,
    ),
    'formulario_reserva': ClientLoader(
      (p) => _formulario_reserva.FormularioReserva(
        cabanasJson: p['cabanasJson'] as String,
      ),
      loader: _formulario_reserva.loadLibrary,
    ),
  },
);
