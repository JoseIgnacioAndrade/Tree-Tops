import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

import '../../../cabanas/presentation/formatos.dart';
import '../../../disponibilidad/presentation/formatos_fecha.dart';
import '../../domain/entities/datos_solicitud.dart';
import '../../domain/entities/parametros_reserva.dart';
import '../formulario_reserva_view_model.dart';
import '../../../../core/theme.dart';

/// Vista del formulario de reserva: dibuja un [EstadoFormulario] y avisa las acciones.
///
/// Componente puro (sin estado ni red); el `@client` que lo usa es
/// `FormularioReserva`. Accesibilidad: cada campo tiene su `<label>`; cada
/// error está junto a su campo y asociado con `aria-describedby`; los avisos
/// se anuncian con `aria-live`. Todo texto del huésped se muestra como texto.
class FormularioReservaView extends StatelessComponent {
  const FormularioReservaView({
    required this.estado,
    required this.alCambiar,
    required this.alEnviar,
    super.key,
  });

  final EstadoFormulario estado;
  final void Function(CampoReserva campo, String valor) alCambiar;
  final void Function() alEnviar;

  /// Id del elemento HTML de cada campo (el `@client` lo usa para dar el foco).
  static String idCampo(CampoReserva campo) => 'reserva-${campo.name}';

  static const idConfirmacion = 'reserva-confirmacion';

  static const _etiquetas = {
    CampoReserva.nombre: 'Nombre',
    CampoReserva.correo: 'Correo electrónico',
    CampoReserva.telefono: 'Teléfono',
    CampoReserva.huespedes: 'Número de huéspedes',
    CampoReserva.mensaje: 'Mensaje (opcional)',
  };

  @override
  Component build(BuildContext context) {
    final estado = this.estado;
    return div(classes: 'reserva', [
      ...switch (estado) {
        FormularioCargando() => [
          p([.text('Cargando…')]),
        ],
        FormularioSinParametros() => [
          p([.text('Elige primero una cabaña y tus fechas')]),
          a(href: '/cabanas', [.text('Cabañas')]),
        ],
        FormularioEditando() => [_resumen(estado.estadia), _formulario(estado)],
        FormularioEnviado(:final estadia, :final solicitud) => [
          section(classes: 'reserva-confirmacion', [
            h2(id: idConfirmacion, attributes: {'tabindex': '-1'}, [.text('¡Solicitud enviada!')]),
            p([.text('La familia revisará tu solicitud y te contactará')]),
            _resumen(estadia, huespedes: solicitud.huespedes),
          ]),
        ],
      },
    ]);
  }

  Component _resumen(EstadiaElegida estadia, {int? huespedes}) {
    final cabana = estadia.cabana;
    final rango = estadia.rango;
    return div(classes: 'reserva-resumen', [
      p(classes: 'reserva-cabana', [.text(cabana.nombre)]),
      p([
        .text(
          '${textoNoches(rango.noches)}: del ${textoFechaCorta(rango.llegada)} al ${textoFechaCorta(rango.salida)}',
        ),
      ]),
      if (huespedes != null)
        p([.text(huespedes == 1 ? '1 huésped' : '$huespedes huéspedes')])
      else
        p([.text(textoCapacidad(cabana.capacidad))]),
      p([.text(textoPrecio(cabana.precio))]),
      if (rango.noches > cabana.precio.noches) p([.text('La familia te confirmará el precio total')]),
    ]);
  }

  Component _formulario(FormularioEditando estado) {
    final aviso = estado.aviso;
    return form(
      noValidate: true,
      // El envío lo hace el botón: con Enter en un campo, el navegador hace clic
      // en el botón submit (envío implícito). Aquí solo se evita recargar la página.
      events: {'submit': (event) => event.preventDefault()},
      [
        for (final campo in CampoReserva.values) _campo(campo, estado),
        p(classes: 'reserva-privacidad', [
          .text(
            'Aviso de privacidad (provisional): usamos tu nombre, tu correo o teléfono y tu mensaje '
            'solo para responder a esta solicitud.',
          ),
        ]),
        div(
          classes: 'reserva-aviso',
          attributes: {'aria-live': 'polite'},
          [
            if (aviso != null) p([.text(aviso.mensaje)]),
            if (aviso == AvisoEnvio.fechasNoDisponibles) a(href: estado.urlOtrasFechas, [.text('Elegir otras fechas')]),
          ],
        ),
        button(
          type: .submit,
          disabled: estado.enviando,
          onClick: alEnviar,
          [.text(estado.enviando ? 'Enviando…' : 'Enviar solicitud')],
        ),
      ],
    );
  }

  Component _campo(CampoReserva campo, FormularioEditando estado) {
    final id = idCampo(campo);
    final idError = '$id-error';
    final error = estado.errores[campo];
    final valor = estado.datos.valor(campo);
    final atributos = {
      'autocomplete': ?switch (campo) {
        CampoReserva.nombre => 'name',
        CampoReserva.correo => 'email',
        CampoReserva.telefono => 'tel',
        _ => null,
      },
      if (campo == CampoReserva.huespedes) 'inputmode': 'numeric',
      if (error != null) ...{'aria-invalid': 'true', 'aria-describedby': idError},
    };

    return div(classes: 'reserva-campo', [
      label(htmlFor: id, [.text(_etiquetas[campo]!)]),
      if (campo == CampoReserva.mensaje)
        textarea(
          id: id,
          rows: 4,
          attributes: atributos,
          onInput: (texto) => alCambiar(campo, texto),
          [.text(valor)],
        )
      else
        input<String>(
          id: id,
          type: switch (campo) {
            CampoReserva.correo => InputType.email,
            CampoReserva.telefono => InputType.tel,
            _ => InputType.text,
          },
          value: valor,
          attributes: atributos,
          onInput: (texto) => alCambiar(campo, texto),
        ),
      if (error != null) p(id: idError, classes: 'reserva-error', [.text(error)]),
    ]);
  }

  @css
  static List<StyleRule> get styles => [
    css('.reserva', [
      css('&').styles(maxWidth: 44.rem),
      css('.reserva-resumen').styles(
        padding: .symmetric(vertical: 1.25.rem, horizontal: 1.5.rem),
        margin: .only(bottom: 1.5.rem),
        border: .all(width: 1.px, color: dorado),
        radius: .all(.circular(18.px)),
        backgroundColor: superficie,
      ),
      css('.reserva-resumen p').styles(
        margin: .symmetric(vertical: 0.3.rem),
        color: textoSuave,
      ),
      css('.reserva-resumen .reserva-cabana').styles(
        margin: .only(bottom: 0.5.rem),
        color: texto,
        fontFamily: fuenteTitulos,
        fontSize: 1.6.rem,
        fontWeight: .w600,
      ),
      // El formulario en una tarjeta (spec 009).
      css('form').styles(
        padding: .all(1.75.rem),
        border: .all(width: 1.px, color: borde),
        radius: .all(.circular(18.px)),
        backgroundColor: superficie,
      ),
      css('label').styles(fontWeight: .w500),
      css('.reserva-campo', [
        css('&').styles(
          display: .flex,
          margin: .only(bottom: 1.rem),
          flexDirection: .column,
          gap: .all(0.25.rem),
        ),
        css('input, textarea').styles(
          padding: .symmetric(vertical: 0.75.rem, horizontal: 1.rem),
          border: .all(width: 1.px, color: const Color('#7D8C82')),
          radius: .all(.circular(12.px)),
          fontSize: 1.rem,
        ),
        css('[aria-invalid="true"]').styles(
          border: .all(width: 2.px, color: colorError),
        ),
      ]),
      css('.reserva-error').styles(margin: .zero, color: colorError),
      css('.reserva-privacidad').styles(color: textoSuave, fontSize: 0.9.rem),
      css('.reserva-aviso p').styles(color: colorError, fontWeight: .bold),
      css(
        'input:focus-visible, textarea:focus-visible, button:focus-visible, a:focus-visible, h2:focus-visible',
      ).styles(
        outline: Outline(width: OutlineWidth(3.px), style: .solid, color: doradoClaro),
      ),
    ]),
  ];
}
