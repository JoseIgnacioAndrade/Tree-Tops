import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

import '../../domain/entities/cabana.dart';
import '../formatos.dart';
import 'seccion_disponibilidad.dart';
import '../../../../core/theme.dart';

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
        // Lista larga (unas 50): en columnas para no alargar la página.
        ul(classes: 'cabana-comodidades', [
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
    css('.cabana-resumen', [
      css('&').styles(display: .flex, flexWrap: .wrap, gap: .all(1.5.rem), color: textoSuave),
      css('.cabana-precio').styles(color: dorado, fontWeight: .w600),
    ]),
    css('.cabana-detalle section').styles(margin: .only(top: 2.5.rem)),
    css('.cabana-detalle p').styles(maxWidth: 48.rem),
    css('.cabana-comodidades', [
      css('&').styles(
        padding: .only(left: 1.25.rem),
        raw: {'columns': '15rem auto', 'column-gap': '2.5rem'},
      ),
      css('li').styles(
        padding: .symmetric(vertical: 0.2.rem),
        color: textoSuave,
        raw: {'break-inside': 'avoid'},
      ),
      css('li::marker').styles(color: dorado),
    ]),
    css('.cabana-galeria', [
      css('&').styles(display: .grid, gap: .all(1.rem)),
      css('&').styles(raw: {'grid-template-columns': 'repeat(auto-fill, minmax(min(100%, 22rem), 1fr))'}),
      css('img').styles(
        width: 100.percent,
        raw: {'aspect-ratio': '4 / 3', 'object-fit': 'cover'},
        border: .all(width: 1.px, color: borde),
        radius: .all(.circular(14.px)),
      ),
    ]),
  ];
}
