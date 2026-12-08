import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

import '../../../../core/domain/fecha.dart';
import '../../domain/usecases/evaluar_seleccion.dart';
import '../disponibilidad_view_model.dart';
import '../formatos_fecha.dart';
import '../../../../core/theme.dart';

/// Vista del calendario: dibuja un [EstadoCalendario] y avisa las acciones.
///
/// Componente puro (sin estado ni red); el `@client` que lo usa es
/// `DisponibilidadCalendario`. Accesibilidad: cada día es un `<button>` nativo
/// (Tab + Enter/Espacio), con `aria-label` completo; "Ocupada" va en texto,
/// no solo en color; los mensajes se anuncian con `aria-live`.
class CalendarioView extends StatelessComponent {
  const CalendarioView({
    required this.estado,
    required this.alMesAnterior,
    required this.alMesSiguiente,
    required this.alElegirDia,
    required this.alReintentar,
    required this.alContinuar,
    super.key,
  });

  final EstadoCalendario estado;
  final void Function() alMesAnterior;
  final void Function() alMesSiguiente;
  final void Function(Fecha dia) alElegirDia;
  final void Function() alReintentar;
  final void Function(String url) alContinuar;

  static const _diasSemana = ['L', 'M', 'X', 'J', 'V', 'S', 'D'];

  @override
  Component build(BuildContext context) {
    final estado = this.estado;
    return div(classes: 'calendario', [
      switch (estado) {
        CalendarioCargando() => _aviso([.text('Cargando…')]),
        CalendarioError(:final mensaje) => _aviso([
          p([.text(mensaje)]),
          button(type: .button, onClick: alReintentar, [.text('Reintentar')]),
        ]),
        CalendarioListo() => _calendario(estado),
      },
    ]);
  }

  Component _aviso(List<Component> hijos) => div(attributes: {'aria-live': 'polite'}, hijos);

  Component _calendario(CalendarioListo estado) {
    return div([
      div(classes: 'calendario-cabecera', [
        button(type: .button, disabled: !estado.puedeIrAnterior, onClick: alMesAnterior, [.text('Mes anterior')]),
        h3([.text(textoMes(estado.mes))]),
        button(type: .button, disabled: !estado.puedeIrSiguiente, onClick: alMesSiguiente, [.text('Mes siguiente')]),
      ]),
      div(classes: 'calendario-dias', [
        for (final inicial in _diasSemana)
          span(classes: 'calendario-semana', attributes: {'aria-hidden': 'true'}, [.text(inicial)]),
        for (var i = 1; i < estado.mes.diaSemanaDelPrimero; i++) span([]),
        for (final dia in estado.mes.dias) _dia(estado, dia),
      ]),
      _aviso([
        p([.text(_mensaje(estado.evaluacion))]),
      ]),
      div(classes: 'calendario-acciones', _acciones(estado)),
    ]);
  }

  /// Con Airbnb (spec 008): enlace a Airbnb en pestaña nueva y, debajo, la
  /// solicitud directa a la familia. Sin Airbnb: "Continuar con la reserva".
  /// Con una selección no válida, el botón principal queda desactivado.
  List<Component> _acciones(CalendarioListo estado) {
    final directa = estado.urlReserva;
    if (!estado.conAirbnb) {
      return [
        button(
          type: .button,
          classes: 'calendario-continuar',
          disabled: directa == null,
          onClick: directa == null ? null : () => alContinuar(directa),
          [.text('Continuar con la reserva')],
        ),
      ];
    }
    final airbnb = estado.urlAirbnb;
    return [
      if (airbnb == null)
        button(type: .button, classes: 'calendario-continuar', disabled: true, [.text('Reservar en Airbnb')])
      else
        a(
          href: airbnb,
          target: Target.blank,
          classes: 'boton calendario-continuar',
          attributes: {'rel': 'noopener noreferrer'},
          [
            .text('Reservar en Airbnb'),
            span(classes: 'solo-lectores', [.text(' (se abre en una pestaña nueva)')]),
            // Espacio no separable: un espacio común se pierde junto al texto oculto.
            span(attributes: {'aria-hidden': 'true'}, [.text('\u00A0↗')]),
          ],
        ),
      if (directa != null)
        a(href: directa, classes: 'calendario-directa', [.text('o solicitar directamente a la familia')]),
    ];
  }

  Component _dia(CalendarioListo estado, Fecha dia) {
    final ocupada = estado.estaOcupada(dia);
    final pasado = estado.esPasado(dia);
    final seleccionado = estado.estaSeleccionado(dia);
    // Ocupada (y no pasada): la etiqueta empieza con lo que se ve, "10 Ocupada".
    final etiqueta = pasado
        ? '${textoFechaLarga(dia)}, no disponible'
        : (ocupada ? textoDiaOcupado(dia) : '${textoFechaLarga(dia)}, libre');
    return button(
      type: .button,
      classes: [
        'calendario-dia',
        if (ocupada) 'ocupada',
        if (seleccionado) 'seleccionado',
      ].join(' '),
      disabled: pasado,
      onClick: () => alElegirDia(dia),
      attributes: {
        'aria-label': '$etiqueta${seleccionado ? ', seleccionada' : ''}',
        'aria-pressed': '$seleccionado',
      },
      [
        span([.text('${dia.dia}')]),
        // Espacio entre el número y "Ocupada" para que el texto visible sea
        // "10 Ocupada" y no "10Ocupada" (no se ve: el botón es una columna flex).
        if (ocupada) ...[
          .text(' '),
          span(classes: 'calendario-ocupada', [.text('Ocupada')]),
        ],
      ],
    );
  }

  static String _mensaje(EstadoSeleccion evaluacion) => switch (evaluacion) {
    SinSeleccion() => 'Elige tu fecha de llegada.',
    SoloLlegada(:final llegada) => 'Llegada: ${textoFechaCorta(llegada)}. Ahora elige la fecha de salida.',
    Valida(:final rango) =>
      '${textoNoches(rango.noches)}: del ${textoFechaCorta(rango.llegada)} al ${textoFechaCorta(rango.salida)}',
    MenorQueMinimo(:final minimo) => 'La estadía mínima es de ${textoNoches(minimo)}',
    ConNochesOcupadas() => 'Esas fechas no están disponibles',
  };

  @css
  static List<StyleRule> get styles => [
    css('.calendario', [
      css('.calendario-cabecera').styles(
        display: .flex,
        flexWrap: .wrap,
        justifyContent: .spaceBetween,
        alignItems: .center,
        gap: .all(0.75.rem),
      ),
      css('.calendario-cabecera h3').styles(margin: .zero, raw: {'text-transform': 'capitalize'}),
      css('.calendario-dias').styles(
        display: .grid,
        margin: .only(top: 1.rem),
        textAlign: .center,
        // minmax(0, 1fr): los días se achican en pantallas angostas.
        raw: {'gap': 'clamp(0.2rem, 1vw, 0.4rem)', 'grid-template-columns': 'repeat(7, minmax(0, 1fr))'},
      ),
      css('.calendario-dia', [
        css('&').styles(
          display: .flex,
          minWidth: .zero,
          minHeight: 3.rem,
          padding: .symmetric(vertical: 0.25.rem, horizontal: .zero),
          border: .all(width: 1.px, color: borde),
          radius: .all(.circular(10.px)),
          flexDirection: .column,
          alignItems: .center,
          justifyContent: .center,
          color: texto,
          backgroundColor: superficie,
        ),
        css('&.ocupada').styles(color: const Color('#F5C9C9'), backgroundColor: const Color('#3B1E1E')),
        css('&.seleccionado').styles(color: fondo, backgroundColor: dorado),
        css('&:disabled').styles(color: const Color('#7D8780'), backgroundColor: fondo),
        css('&:focus-visible').styles(
          outline: Outline(width: OutlineWidth(3.px), style: .solid, color: doradoClaro),
        ),
      ]),
      css('.calendario-semana').styles(
        color: textoSuave,
        fontSize: 0.8.rem,
        fontWeight: .w600,
        letterSpacing: 0.12.em,
      ),
      css(
        '.calendario-ocupada',
      ).styles(maxWidth: 100.percent, overflow: .hidden, fontSize: 0.7.rem, raw: {'text-overflow': 'clip'}),
      css('.calendario-acciones').styles(
        display: .flex,
        margin: .only(top: 1.rem),
        flexDirection: .column,
        alignItems: .start,
        gap: .all(0.75.rem),
      ),
      css('.calendario-directa').styles(color: textoSuave, fontSize: 0.95.rem),
      css('.calendario-directa:hover').styles(color: doradoClaro),
    ]),
  ];
}
