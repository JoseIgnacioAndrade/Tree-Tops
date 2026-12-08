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
      if (cabana.ubicacion case final ubicacion?) _ubicacion(ubicacion),
      section([
        h2([.text('Fotos')]),
        div(classes: 'cabana-galeria', [
          for (final foto in cabana.fotos) img(src: foto.ruta, alt: foto.alt),
        ]),
      ]),
      SeccionDisponibilidad(cabana: cabana, mesesHaciaAdelante: mesesHaciaAdelante),
    ]);
  }

  /// Sector aproximado y enlace al mapa en pestaña nueva (spec 010).
  static Component _ubicacion(String ubicacion) => section(classes: 'cabana-ubicacion', [
    h2([.text('Ubicación')]),
    p(classes: 'cabana-ubicacion-lugar', [.text(ubicacion)]),
    p([.text('Ubicación aproximada: se muestra el sector, no la dirección exacta.')]),
    a(
      href: urlMapa(ubicacion),
      target: Target.blank,
      classes: 'cabana-boton',
      attributes: {'rel': 'noopener noreferrer'},
      [
        .text('Ver en el mapa'),
        span(classes: 'solo-lectores', [.text(' (se abre en una pestaña nueva)')]),
        // Espacio no separable: un espacio común se pierde junto al texto oculto.
        span(attributes: {'aria-hidden': 'true'}, [.text('\u00A0↗')]),
      ],
    ),
  ]);

  @css
  static List<StyleRule> get styles => [
    // Capacidad, precio y estadía mínima como etiquetas (spec 009).
    css('.cabana-resumen', [
      css('&').styles(display: .flex, margin: .zero, flexWrap: .wrap, gap: .all(0.6.rem)),
      css('span').styles(
        padding: .symmetric(vertical: 0.45.rem, horizontal: 1.rem),
        border: .all(width: 1.px, color: borde),
        radius: .all(.circular(999.px)),
        color: texto,
        fontSize: 0.95.rem,
        backgroundColor: superficie,
      ),
      css('.cabana-precio').styles(
        border: .all(width: 1.px, color: dorado),
        color: dorado,
        fontWeight: .w600,
      ),
    ]),
    // "Consultar disponibilidad" con forma de botón.
    css('.cabana-boton', [
      css('&').styles(
        display: .inlineFlex,
        padding: .symmetric(vertical: 0.75.rem, horizontal: 1.6.rem),
        margin: .only(top: 1.5.rem),
        border: .all(width: 1.px, color: dorado),
        radius: .all(.circular(999.px)),
        color: dorado,
        fontWeight: .w600,
        textDecoration: TextDecoration(line: .none),
        raw: {'transition': 'background-color 0.2s, color 0.2s'},
      ),
      css('&:hover').styles(color: fondo, backgroundColor: dorado),
    ]),
    // Cada sección en una tarjeta.
    css('.cabana-detalle > section', [
      css('&').styles(
        margin: .only(top: 1.5.rem),
        border: .all(width: 1.px, color: borde),
        radius: .all(.circular(18.px)),
        backgroundColor: superficie,
        // Menos relleno en el celular para que el calendario tenga espacio.
        raw: {'padding': 'clamp(1rem, 4vw, 1.75rem)', 'box-shadow': '0 18px 40px rgba(0, 0, 0, 0.25)'},
      ),
      css('h2').styles(
        margin: .only(bottom: 1.rem),
        raw: {'font-size': 'clamp(1.6rem, 3vw, 2.1rem)'},
      ),
    ]),
    css('.cabana-detalle p').styles(maxWidth: 48.rem),
    css('.cabana-detalle > section > p').styles(margin: .zero, color: textoSuave, lineHeight: 1.75.em),
    // Comodidades: cuadrícula de etiquetas con ✓ (decorativo, sin viñetas).
    css('.cabana-comodidades', [
      css('&').styles(
        display: .grid,
        padding: .zero,
        margin: .zero,
        gap: .all(0.6.rem),
        listStyle: .none,
        raw: {'grid-template-columns': 'repeat(auto-fill, minmax(min(100%, 15rem), 1fr))'},
      ),
      css('li').styles(
        display: .flex,
        padding: .symmetric(vertical: 0.6.rem, horizontal: 0.9.rem),
        border: .all(width: 1.px, color: borde),
        radius: .all(.circular(12.px)),
        alignItems: .center,
        gap: .all(0.6.rem),
        color: texto,
        fontSize: 0.95.rem,
        backgroundColor: fondo,
      ),
      css('li::before').styles(color: dorado, fontWeight: .w700, raw: {'content': '"✓"'}),
    ]),
    css('.cabana-ubicacion .cabana-ubicacion-lugar').styles(
      margin: .only(bottom: 0.5.rem),
      color: texto,
      fontFamily: fuenteTitulos,
      fontSize: 1.5.rem,
    ),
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
