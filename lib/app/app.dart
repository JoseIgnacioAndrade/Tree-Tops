import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';
import 'package:jaspr_router/jaspr_router.dart';

import '../core/header.dart';
import '../core/no_encontrada_page.dart';
import '../core/pie_pagina.dart';
import '../features/cabanas/domain/entities/catalogo_cabanas.dart';
import '../features/cabanas/presentation/pages/cabana_detalle_page.dart';
import '../features/cabanas/presentation/pages/cabanas_page.dart';
import '../features/home/presentation/pages/home_page.dart';
import '../features/panel/presentation/pages/panel_page.dart';
import '../features/reservas/presentation/cabanas_reservables_json.dart';
import '../features/reservas/presentation/pages/reservar_page.dart';
import 'di.dart';

/// Componente raíz del sitio: cabecera, rutas y pie de página.
///
/// Con rutas multi-page, este componente solo se construye en el servidor
/// durante el pre-render; nunca se ejecuta en el navegador.
///
/// En modo static Jaspr no admite rutas con parámetros (`/cabanas/:id`), así que
/// se registra una ruta por cabaña del [catalogo] (ver plan 002).
class App extends StatelessComponent {
  const App({required this.catalogo, super.key});

  final CatalogoCabanas catalogo;

  @override
  Component build(BuildContext context) {
    return div(classes: 'main', [
      const Header(),
      Router(
        routes: [
          Route(
            path: '/',
            builder: (context, state) => HomePage(obtenerContenido: sl(), catalogo: catalogo),
          ),
          Route(
            path: '/cabanas',
            builder: (context, state) => CabanasPage(catalogo: catalogo),
          ),
          for (final cabana in catalogo.cabanas)
            Route(
              path: '/cabanas/${cabana.id}',
              builder: (context, state) =>
                  CabanaDetallePage(cabana: cabana, mesesHaciaAdelante: catalogo.mesesHaciaAdelante),
            ),
          Route(
            path: '/reservar',
            builder: (context, state) => ReservarPage(cabanasJson: cabanasReservablesAJson(catalogo)),
          ),
          Route(
            path: '/panel',
            builder: (context, state) => PanelPage(cabanasJson: cabanasReservablesAJson(catalogo)),
          ),
          Route(path: '/404.html', builder: (context, state) => const NoEncontradaPage()),
        ],
      ),
      PiePagina(anio: DateTime.now().year),
    ]);
  }

  @css
  static List<StyleRule> get styles => [
    css('.main', [
      css('&').styles(
        display: .flex,
        minHeight: 100.vh,
        flexDirection: .column,
      ),
    ]),
  ];
}
