import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

import '../../../../core/domain/contenido.dart';
import '../../../../core/theme.dart';
import '../../../cabanas/domain/entities/catalogo_cabanas.dart';
import '../../../cabanas/presentation/components/cabana_card.dart';

/// Franja con los datos clave del lodge (spec 006, criterio 3). La cantidad de
/// cabañas y la estadía mínima salen del catálogo, no se escriben a mano.
class DatosRapidos extends StatelessComponent {
  const DatosRapidos({required this.ubicacion, required this.catalogo, super.key});

  final String ubicacion;
  final CatalogoCabanas catalogo;

  @override
  Component build(BuildContext context) {
    final cantidad = catalogo.cabanas.length;
    final estadia = catalogo.estadiaMinimaNoches;
    return section(
      classes: 'datos-rapidos',
      attributes: {'aria-label': 'Datos del lodge'},
      [
        ul([
          if (!esPendiente(ubicacion)) li([.text(ubicacion)]),
          li([.text(cantidad == 1 ? '1 cabaña' : '$cantidad cabañas')]),
          if (estadia != null) li([.text('Desde $estadia noches')]),
        ]),
      ],
    );
  }

  @css
  static List<StyleRule> get styles => [
    css('.datos-rapidos', [
      css('&').styles(
        border: .symmetric(
          vertical: .solid(color: borde, width: 1.px),
        ),
        backgroundColor: superficie,
      ),
      css('ul').styles(
        display: .flex,
        maxWidth: anchoContenido,
        padding: .symmetric(vertical: 1.25.rem, horizontal: 1.5.rem),
        margin: .symmetric(horizontal: .auto),
        flexWrap: .wrap,
        justifyContent: .center,
        gap: Gap(row: 0.5.rem, column: 2.5.rem),
        listStyle: .none,
      ),
      css('li').styles(
        color: dorado,
        fontSize: 0.85.rem,
        fontWeight: .w500,
        textTransform: .upperCase,
        letterSpacing: 0.14.em,
      ),
    ]),
  ];
}

/// Texto de presentación del lodge. No se muestra si el texto sigue pendiente.
class PresentacionLodge extends StatelessComponent {
  const PresentacionLodge({required this.titulo, required this.texto, super.key});

  final String titulo;
  final String texto;

  @override
  Component build(BuildContext context) {
    if (esPendiente(texto)) return const Component.empty();
    return section(classes: 'seccion-inicio presentacion', [
      h2([.text('Bienvenidos a $titulo')]),
      p([.text(texto)]),
    ]);
  }

  @css
  static List<StyleRule> get styles => [
    css('.seccion-inicio').styles(
      maxWidth: anchoContenido,
      padding: .symmetric(vertical: 5.rem, horizontal: 1.5.rem),
      margin: .symmetric(horizontal: .auto),
    ),
    css('.presentacion', [
      css('&').styles(maxWidth: 48.rem, textAlign: .center),
      css('p').styles(
        margin: .zero,
        color: textoSuave,
        fontFamily: fuenteTitulos,
        raw: {'font-size': 'clamp(1.35rem, 2.6vw, 1.75rem)'},
        lineHeight: 1.5.em,
      ),
    ]),
  ];
}

/// Las cabañas del lodge en tarjetas (spec 006, criterio 2). Es el destino del
/// enlace "Conocer las cabañas" de la portada.
class NuestrasCabanas extends StatelessComponent {
  const NuestrasCabanas({required this.catalogo, super.key});

  final CatalogoCabanas catalogo;

  @override
  Component build(BuildContext context) {
    return section(id: 'nuestras-cabanas', classes: 'seccion-inicio nuestras-cabanas', [
      h2([.text('Nuestras cabañas')]),
      div(classes: 'tarjetas-cabanas', [
        for (final cabana in catalogo.cabanas) CabanaCard(cabana: cabana, nivelTitulo: 3),
      ]),
    ]);
  }

  @css
  static List<StyleRule> get styles => [
    css('.nuestras-cabanas', [
      css('&').styles(raw: {'scroll-margin-top': '5rem'}),
      css('h2').styles(
        margin: .only(bottom: 2.rem),
        textAlign: .center,
      ),
    ]),
    css('.tarjetas-cabanas').styles(
      display: .grid,
      gap: .all(1.75.rem),
      raw: {'grid-template-columns': 'repeat(auto-fit, minmax(min(100%, 18rem), 1fr))'},
    ),
  ];
}

/// Cierre de la página: invita a reservar.
class LlamadoFinal extends StatelessComponent {
  const LlamadoFinal({super.key});

  @override
  Component build(BuildContext context) {
    return section(classes: 'llamado-final', [
      h2([.text('¿Listo para tu próxima escapada?')]),
      p([.text('Elige tu cabaña, revisa las noches libres y envía tu solicitud.')]),
      a(href: '/cabanas', classes: 'boton', [.text('Ver las cabañas')]),
    ]);
  }

  @css
  static List<StyleRule> get styles => [
    css('.llamado-final', [
      css('&').styles(
        padding: .symmetric(vertical: 5.rem, horizontal: 1.5.rem),
        border: .only(
          top: .solid(color: borde, width: 1.px),
        ),
        textAlign: .center,
        raw: {'background': 'radial-gradient(ellipse at center, #1E3026 0%, #0E1712 70%)'},
      ),
      css('p').styles(
        margin: .only(top: .zero, bottom: 2.rem),
        color: textoSuave,
      ),
    ]),
  ];
}
