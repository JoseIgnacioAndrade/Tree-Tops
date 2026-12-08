// dart format off
// ignore_for_file: type=lint

// GENERATED FILE, DO NOT MODIFY
// Generated with jaspr_builder

import 'package:jaspr/server.dart';
import 'package:tree_tops_web/app/app.dart' as _app;
import 'package:tree_tops_web/core/header.dart' as _header;
import 'package:tree_tops_web/core/pie_pagina.dart' as _pie_pagina;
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
import 'package:tree_tops_web/features/home/presentation/components/secciones_inicio.dart'
    as _secciones_inicio;
import 'package:tree_tops_web/features/panel/presentation/components/panel_familia.dart'
    as _panel_familia;
import 'package:tree_tops_web/features/panel/presentation/components/panel_familia_view.dart'
    as _panel_familia_view;
import 'package:tree_tops_web/features/reservas/presentation/components/formulario_reserva.dart'
    as _formulario_reserva;
import 'package:tree_tops_web/features/reservas/presentation/components/formulario_reserva_view.dart'
    as _formulario_reserva_view;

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
    _panel_familia.PanelFamilia: ClientTarget<_panel_familia.PanelFamilia>(
      'panel_familia',
      params: __panel_familiaPanelFamilia,
    ),
    _formulario_reserva.FormularioReserva:
        ClientTarget<_formulario_reserva.FormularioReserva>(
          'formulario_reserva',
          params: __formulario_reservaFormularioReserva,
        ),
  },
  styles: () => [
    ..._theme.styles,
    ..._app.App.styles,
    ..._header.Header.styles,
    ..._pie_pagina.PiePagina.styles,
    ..._cabana_card.CabanaCard.styles,
    ..._cabana_detalle.CabanaDetalle.styles,
    ..._cabanas_page.CabanasPage.styles,
    ..._calendario_view.CalendarioView.styles,
    ..._hero_section.HeroSection.styles,
    ..._secciones_inicio.DatosRapidos.styles,
    ..._secciones_inicio.LlamadoFinal.styles,
    ..._secciones_inicio.NuestrasCabanas.styles,
    ..._secciones_inicio.PresentacionLodge.styles,
    ..._panel_familia_view.PanelFamiliaView.styles,
    ..._formulario_reserva_view.FormularioReservaView.styles,
  ],
);

Map<String, Object?> __disponibilidad_calendarioDisponibilidadCalendario(
  _disponibilidad_calendario.DisponibilidadCalendario c,
) => {
  'cabanaId': c.cabanaId,
  'estadiaMinimaNoches': c.estadiaMinimaNoches,
  'mesesHaciaAdelante': c.mesesHaciaAdelante,
  'enlaceAirbnb': c.enlaceAirbnb,
};
Map<String, Object?> __panel_familiaPanelFamilia(
  _panel_familia.PanelFamilia c,
) => {'cabanasJson': c.cabanasJson};
Map<String, Object?> __formulario_reservaFormularioReserva(
  _formulario_reserva.FormularioReserva c,
) => {'cabanasJson': c.cabanasJson};
