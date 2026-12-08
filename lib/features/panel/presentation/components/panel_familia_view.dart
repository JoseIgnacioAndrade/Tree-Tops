import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';
import 'package:universal_web/web.dart' as web;

import '../../../disponibilidad/presentation/formatos_fecha.dart';
import '../../domain/entities/reserva_gestionada.dart';
import '../panel_view_model.dart';
import '../../../../core/theme.dart';

/// Acciones que la vista del panel avisa al ViewModel.
class AccionesPanel {
  const AccionesPanel({
    required this.cambiarCorreo,
    required this.cambiarContrasena,
    required this.iniciarSesion,
    required this.reintentar,
    required this.cerrarSesion,
    required this.pedirAprobar,
    required this.pedirRechazar,
    required this.confirmar,
    required this.cancelar,
  });

  final void Function(String correo) cambiarCorreo;
  final void Function(String contrasena) cambiarContrasena;
  final void Function() iniciarSesion;
  final void Function() reintentar;
  final void Function() cerrarSesion;
  final void Function(ReservaGestionada reserva) pedirAprobar;
  final void Function(ReservaGestionada reserva) pedirRechazar;
  final void Function() confirmar;
  final void Function() cancelar;
}

/// Vista del panel de la familia: dibuja un [EstadoPanel] y avisa las [acciones].
///
/// Componente puro (sin estado ni red); el `@client` que lo usa es
/// `PanelFamilia`. Todo texto de los huéspedes se muestra **como texto**
/// (Jaspr lo escapa), nunca como HTML.
class PanelFamiliaView extends StatelessComponent {
  const PanelFamiliaView({
    required this.estado,
    required this.contrasena,
    required this.nombreCabana,
    required this.acciones,
    super.key,
  });

  final EstadoPanel estado;

  /// Lo escrito en "Contraseña" (el ViewModel lo borra después de cada intento).
  final String contrasena;
  final String Function(String cabanaId) nombreCabana;
  final AccionesPanel acciones;

  /// Ids que el `@client` usa para mover el foco.
  static const idCorreo = 'panel-correo';
  static const idCancelar = 'panel-confirmacion-cancelar';
  static String idBoton(AccionPanel accion, ReservaGestionada reserva) =>
      'panel-${accion.name}-${reserva.solicitud.id}';

  @override
  Component build(BuildContext context) {
    final estado = this.estado;
    return div(classes: 'panel', [
      switch (estado) {
        PanelSinSesion() => _inicioSesion(estado),
        PanelCargando() => p([.text('Cargando…')]),
        PanelError(:final mensaje) => div([
          p([.text(mensaje)]),
          button(type: .button, onClick: acciones.reintentar, [.text('Reintentar')]),
          _botonCerrarSesion(),
        ]),
        PanelListo() => _panel(estado),
      },
    ]);
  }

  Component _inicioSesion(PanelSinSesion estado) {
    final error = estado.error;
    return form(
      attributes: {'aria-label': 'Iniciar sesión'},
      noValidate: true,
      // El botón envía; con Enter en un campo, el navegador hace clic en él.
      events: {'submit': (event) => event.preventDefault()},
      [
        div(classes: 'panel-campo', [
          label(htmlFor: idCorreo, [.text('Correo electrónico')]),
          input<String>(
            id: idCorreo,
            type: InputType.email,
            value: estado.correo,
            attributes: const {'autocomplete': 'username'},
            onInput: acciones.cambiarCorreo,
          ),
        ]),
        div(classes: 'panel-campo', [
          label(htmlFor: 'panel-contrasena', [.text('Contraseña')]),
          input<String>(
            id: 'panel-contrasena',
            type: InputType.password,
            value: contrasena,
            attributes: const {'autocomplete': 'current-password'},
            onInput: acciones.cambiarContrasena,
          ),
        ]),
        if (error != null) p(classes: 'panel-error', attributes: {'role': 'alert'}, [.text(error)]),
        button(
          type: .submit,
          disabled: estado.entrando,
          onClick: acciones.iniciarSesion,
          [.text(estado.entrando ? 'Entrando…' : 'Iniciar sesión')],
        ),
      ],
    );
  }

  Component _panel(PanelListo estado) {
    final aviso = estado.aviso;
    final confirmacion = estado.confirmacion;
    return div([
      div(classes: 'panel-barra', [_botonCerrarSesion()]),
      div(
        classes: 'panel-aviso',
        attributes: {'aria-live': 'polite'},
        [
          if (aviso != null) p([.text(aviso)]),
        ],
      ),
      if (confirmacion != null) _dialogo(confirmacion, estado.procesando),
      _seccion('panel-pendientes', 'Pendientes', estado.pendientes, estado.procesando, conAcciones: true),
      _seccion('panel-aprobadas', 'Aprobadas', estado.aprobadas, estado.procesando),
      _seccion('panel-rechazadas', 'Rechazadas', estado.rechazadas, estado.procesando),
    ]);
  }

  Component _botonCerrarSesion() => button(type: .button, onClick: acciones.cerrarSesion, [.text('Cerrar sesión')]);

  Component _seccion(
    String id,
    String titulo,
    List<ReservaGestionada> reservas,
    bool procesando, {
    bool conAcciones = false,
  }) {
    return section(
      attributes: {'aria-labelledby': id},
      [
        h2(id: id, [.text('$titulo (${reservas.length})')]),
        if (reservas.isEmpty)
          p([.text('No hay solicitudes')])
        else
          for (final reserva in reservas) _tarjeta(reserva, procesando, conAcciones: conAcciones),
      ],
    );
  }

  Component _tarjeta(ReservaGestionada reserva, bool procesando, {required bool conAcciones}) {
    final s = reserva.solicitud;
    final contacto = [s.correo, s.telefono].where((dato) => dato.isNotEmpty).join(' · ');
    final datos = [
      ('Cabaña', nombreCabana(s.cabanaId)),
      ('Fechas', 'del ${textoFechaCorta(s.rango.llegada)} al ${textoFechaCorta(s.rango.salida)}'),
      ('Noches', '${s.rango.noches}'),
      ('Huéspedes', '${s.huespedes}'),
      ('Contacto', contacto),
      ('Mensaje', s.mensaje.isEmpty ? 'Sin mensaje' : s.mensaje),
    ];
    return article(classes: 'panel-solicitud', [
      h3([.text(s.nombre)]),
      dl([
        for (final (termino, valor) in datos) ...[
          dt([.text(termino)]),
          dd([.text(valor)]),
        ],
      ]),
      if (conAcciones)
        div(classes: 'panel-acciones', [
          button(
            id: idBoton(AccionPanel.aprobar, reserva),
            type: .button,
            disabled: procesando,
            onClick: () => acciones.pedirAprobar(reserva),
            [.text('Aprobar')],
          ),
          button(
            id: idBoton(AccionPanel.rechazar, reserva),
            type: .button,
            disabled: procesando,
            onClick: () => acciones.pedirRechazar(reserva),
            [.text('Rechazar')],
          ),
        ]),
    ]);
  }

  /// Confirmación (control humano). Escape cancela; el foco lo mueve el `@client`.
  Component _dialogo(Confirmacion confirmacion, bool procesando) {
    return div(
      classes: 'panel-dialogo',
      attributes: {'role': 'alertdialog', 'aria-modal': 'true', 'aria-labelledby': 'panel-confirmacion-pregunta'},
      events: {
        'keydown': (event) {
          if ((event as web.KeyboardEvent).key == 'Escape') acciones.cancelar();
        },
      },
      [
        p(id: 'panel-confirmacion-pregunta', [.text(confirmacion.pregunta)]),
        button(
          type: .button,
          disabled: procesando,
          onClick: acciones.confirmar,
          [.text(confirmacion.accion == AccionPanel.aprobar ? 'Sí, aprobar' : 'Sí, rechazar')],
        ),
        button(id: idCancelar, type: .button, disabled: procesando, onClick: acciones.cancelar, [.text('Cancelar')]),
      ],
    );
  }

  @css
  static List<StyleRule> get styles => [
    css('.panel', [
      css('&').styles(maxWidth: 50.rem),
      css('.panel-campo').styles(
        display: .flex,
        margin: .only(bottom: 1.rem),
        flexDirection: .column,
        gap: .all(0.25.rem),
      ),
      css('.panel-campo input').styles(
        padding: .symmetric(vertical: 0.75.rem, horizontal: 1.rem),
        border: .all(width: 1.px, color: const Color('#7D8C82')),
        radius: .all(.circular(12.px)),
        fontSize: 1.rem,
      ),
      css('.panel-campo label').styles(fontWeight: .w500),
      // Inicio de sesión en una tarjeta angosta (spec 009).
      css('form').styles(
        maxWidth: 28.rem,
        padding: .all(1.75.rem),
        border: .all(width: 1.px, color: borde),
        radius: .all(.circular(18.px)),
        backgroundColor: superficie,
      ),
      css('.panel-error, .panel-aviso p').styles(color: colorError, fontWeight: .bold),
      css('.panel-barra').styles(display: .flex, justifyContent: .end),
      css('.panel-solicitud').styles(
        padding: .all(1.5.rem),
        margin: .only(bottom: 1.rem),
        border: .all(width: 1.px, color: borde),
        radius: .all(.circular(18.px)),
        backgroundColor: superficie,
      ),
      // Datos de la solicitud en dos columnas: etiqueta y valor.
      css('.panel-solicitud dl').styles(
        display: .grid,
        gap: Gap(row: 0.4.rem, column: 1.5.rem),
        raw: {'grid-template-columns': 'max-content 1fr'},
      ),
      css('.panel-solicitud dt').styles(color: textoSuave, fontWeight: .w600),
      css('.panel-solicitud dd').styles(margin: .zero),
      css('.panel-acciones').styles(display: .flex, gap: .all(0.5.rem)),
      css('.panel-dialogo').styles(
        padding: .all(1.rem),
        margin: .only(bottom: 1.rem),
        border: .all(width: 2.px, color: dorado),
        radius: .all(.circular(18.px)),
        backgroundColor: superficieAlta,
      ),
      css('button:focus-visible, input:focus-visible').styles(
        outline: Outline(width: OutlineWidth(3.px), style: .solid, color: doradoClaro),
      ),
    ]),
  ];
}
