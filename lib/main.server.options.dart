// dart format off
// ignore_for_file: type=lint

// GENERATED FILE, DO NOT MODIFY
// Generated with jaspr_builder

import 'package:jaspr/server.dart';
import 'package:tree_tops_web/app/app.dart' as _app;
import 'package:tree_tops_web/core/header.dart' as _header;
import 'package:tree_tops_web/core/theme.dart' as _theme;
import 'package:tree_tops_web/features/cabanas/presentation/components/cabana_card.dart'
    as _cabana_card;
import 'package:tree_tops_web/features/cabanas/presentation/components/cabana_detalle.dart'
    as _cabana_detalle;
import 'package:tree_tops_web/features/cabanas/presentation/pages/cabanas_page.dart'
    as _cabanas_page;
import 'package:tree_tops_web/features/disponibilidad/presentation/components/calendario_view.dart'
    as _calendario_view;
import 'package:tree_tops_web/features/disponibilidad/presentation/components/disponibilidad_calendario.dart'
    as _disponibilidad_calendario;
import 'package:tree_tops_web/features/home/presentation/components/hero_section.dart'
    as _hero_section;

/// Default [ServerOptions] for use with your Jaspr project.
///
/// Use this to initialize Jaspr **before** calling [runApp].
///
/// Example:
/// ```dart
/// import 'main.server.options.dart';
///
/// void main() {
///   Jaspr.initializeApp(
///     options: defaultServerOptions,
///   );
///
///   runApp(...);
/// }
/// ```
ServerOptions get defaultServerOptions => ServerOptions(
  clientId: 'main.client.dart.js',
  clients: {
    _disponibilidad_calendario.DisponibilidadCalendario:
        ClientTarget<_disponibilidad_calendario.DisponibilidadCalendario>(
          'disponibilidad_calendario',
          params: __disponibilidad_calendarioDisponibilidadCalendario,
        ),
  },
  styles: () => [
    ..._theme.styles,
    ..._app.App.styles,
    ..._header.Header.styles,
    ..._cabana_card.CabanaCard.styles,
    ..._cabana_detalle.CabanaDetalle.styles,
    ..._cabanas_page.CabanasPage.styles,
    ..._calendario_view.CalendarioView.styles,
    ..._hero_section.HeroSection.styles,
  ],
);

Map<String, Object?> __disponibilidad_calendarioDisponibilidadCalendario(
  _disponibilidad_calendario.DisponibilidadCalendario c,
) => {
  'cabanaId': c.cabanaId,
  'estadiaMinimaNoches': c.estadiaMinimaNoches,
  'mesesHaciaAdelante': c.mesesHaciaAdelante,
};
