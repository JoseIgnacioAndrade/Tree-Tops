import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

import '../../domain/entities/cabana.dart';
import '../formatos.dart';
import 'seccion_disponibilidad.dart';

/// Información completa de una cabaña (va debajo del h1 de la página).
class CabanaDetalle extends StatelessComponent {
  const CabanaDetalle({required this.cabana, this.mesesHaciaAdelante = 12, super.key});

  final Cabana cabana;

  /// Hasta cuántos meses hacia adelante se puede consultar (de `content/cabanas.json`).
  final int mesesHaciaAdelante;

  @override
  Component build(BuildContext context) {
    return div(classes: 'cabana-detalle', [
      p(classes: 'cabana-resumen', [
        span([.text(textoCapacidad(cabana.capacidad))]),
        span(classes: 'cabana-precio', [.text(textoPrecio(cabana.precio))]),
        span([.text(textoEstadiaMinima(cabana.estadiaMinimaNoches))]),
      ]),
      // Ruta completa: Jaspr agrega <base href="/"> y "#disponibilidad" llevaría al inicio.
      a(href: '/cabanas/${cabana.id}#disponibilidad', classes: 'cabana-boton', [.text('Consultar disponibilidad')]),
      section([
        h2([.text('Descripción')]),
        p([.text(cabana.descripcion)]),
      ]),
      section([
        h2([.text('Comodidades')]),
        ul([
          for (final comodidad in cabana.comodidades) li([.text(comodidad)]),
        ]),
      ]),
      section([
        h2([.text('Fotos')]),
        div(classes: 'cabana-galeria', [
          for (final foto in cabana.fotos) img(src: foto.ruta, alt: foto.alt),
        ]),
      ]),
      SeccionDisponibilidad(cabana: cabana, mesesHaciaAdelante: mesesHaciaAdelante),
    ]);
  }

  @css
  static List<StyleRule> get styles => [
    css('.cabana-resumen').styles(display: .flex, flexWrap: .wrap, gap: .all(1.5.rem)),
    css('.cabana-galeria', [
      css('&').styles(display: .grid, gap: .all(1.rem)),
      css('img').styles(width: 100.percent, height: .auto, radius: .all(.circular(6.px))),
    ]),
  ];
}
