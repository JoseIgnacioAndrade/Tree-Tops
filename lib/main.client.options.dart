// dart format off
// ignore_for_file: type=lint

// GENERATED FILE, DO NOT MODIFY
// Generated with jaspr_builder

import 'package:jaspr/client.dart';

import 'package:tree_tops_web/features/disponibilidad/presentation/components/disponibilidad_calendario.dart'
    deferred as _disponibilidad_calendario;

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
      ),
      loader: _disponibilidad_calendario.loadLibrary,
    ),
  },
);
