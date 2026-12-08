import 'package:jaspr/dom.dart';
import 'package:jaspr_test/jaspr_test.dart';
import 'package:tree_tops_web/core/domain/fecha.dart';
import 'package:tree_tops_web/core/domain/rango_fechas.dart';
import 'package:tree_tops_web/features/panel/domain/entities/reserva_gestionada.dart';
import 'package:tree_tops_web/features/panel/presentation/components/panel_familia_view.dart';
import 'package:tree_tops_web/features/panel/presentation/panel_view_model.dart';
import 'package:tree_tops_web/features/reservas/domain/entities/solicitud_reserva.dart';

ReservaGestionada reserva(
  String id,
  String nombre, {
  String correo = 'ficticio@ejemplo.test',
  String telefono = '',
  String mensaje = '',
  EstadoReserva estado = EstadoReserva.pendiente,
}) => ReservaGestionada(
  solicitud: SolicitudReserva(
    id: id,
    cabanaId: 'casa-de-piedra',
    rango: RangoFechas(llegada: Fecha(2027, 2, 1), salida: Fecha(2027, 2, 6)),
    huespedes: 6,
    nombre: nombre,
    correo: correo,
    telefono: telefono,
    mensaje: mensaje,
  ),
  estado: estado,
);

final uno = reserva('r1', 'Huésped Uno', telefono: '+593 99 000 0000', mensaje: 'Llegamos en la tarde.');

PanelListo listo({
  List<ReservaGestionada>? pendientes,
  List<ReservaGestionada> aprobadas = const [],
  Confirmacion? confirmacion,
  String? aviso,
  bool procesando = false,
}) => PanelListo(
  pendientes: pendientes ?? [uno],
  aprobadas: aprobadas,
  rechazadas: const [],
  confirmacion: confirmacion,
  aviso: aviso,
  procesando: procesando,
);

/// Registra las acciones que la vista avisa.
class _Registro {
  final eventos = <String>[];

  AccionesPanel get acciones => AccionesPanel(
    cambiarCorreo: (v) => eventos.add('correo:$v'),
    cambiarContrasena: (v) => eventos.add('contrasena:$v'),
    iniciarSesion: () => eventos.add('iniciarSesion'),
    reintentar: () => eventos.add('reintentar'),
    cerrarSesion: () => eventos.add('cerrarSesion'),
    pedirAprobar: (r) => eventos.add('aprobar:${r.solicitud.id}'),
    pedirRechazar: (r) => eventos.add('rechazar:${r.solicitud.id}'),
    confirmar: () => eventos.add('confirmar'),
    cancelar: () => eventos.add('cancelar'),
  );
}

Finder boton(String texto) => find.ancestor(of: find.text(texto), matching: find.byType(button));

Finder porId<T>(String id) => find.byComponentPredicate(
  (c) =>
      c is T &&
      switch (c) {
        final input i => i.id == id,
        final div d => d.id == id,
        final p e => e.id == id,
        final section s => s.id == id,
        _ => false,
      },
);

Map<String, String> atributosDe(Finder finder) => switch (finder.evaluate().single.component) {
  final input c => c.attributes ?? const {},
  final form c => c.attributes ?? const {},
  final div c => c.attributes ?? const {},
  final p c => c.attributes ?? const {},
  final section c => c.attributes ?? const {},
  _ => const {},
};

void main() {
  late _Registro registro;

  setUp(() => registro = _Registro());

  PanelFamiliaView vista(EstadoPanel estado, {String contrasena = ''}) => PanelFamiliaView(
    estado: estado,
    contrasena: contrasena,
    nombreCabana: (id) => id == 'casa-de-piedra' ? 'Casa de Piedra' : id,
    acciones: registro.acciones,
  );

  group('inicio de sesión', () {
    testComponents('formulario "Iniciar sesión" con etiquetas y sin solicitudes (criterio 1)', (tester) async {
      tester.pumpComponent(vista(const PanelSinSesion(correo: 'familia@ejemplo.test')));

      expect(atributosDe(find.byType(form)), containsPair('aria-label', 'Iniciar sesión'));
      final correo = porId<input>('panel-correo').evaluate().single.component as input;
      expect(correo.value, 'familia@ejemplo.test');
      expect(correo.type, InputType.email);
      final contrasena = porId<input>('panel-contrasena').evaluate().single.component as input;
      expect(contrasena.type, InputType.password);
      expect(contrasena.attributes, containsPair('autocomplete', 'current-password'));
      for (final (texto, id) in [('Correo electrónico', 'panel-correo'), ('Contraseña', 'panel-contrasena')]) {
        final etiqueta = find.ancestor(of: find.text(texto), matching: find.byType(label));
        expect((etiqueta.evaluate().single.component as label).htmlFor, id);
      }
      expect(find.byType(article), findsNothing);
    });

    testComponents('el error se anuncia con role="alert" (criterios 2 y 3)', (tester) async {
      tester.pumpComponent(vista(const PanelSinSesion(error: 'Correo o contraseña incorrectos')));

      final error = find.ancestor(of: find.text('Correo o contraseña incorrectos'), matching: find.byType(p));
      expect(atributosDe(error), containsPair('role', 'alert'));
    });

    testComponents('avisa lo escrito y el envío; mientras entra, "Entrando…" desactivado', (tester) async {
      tester.pumpComponent(vista(const PanelSinSesion()));

      (porId<input>('panel-correo').evaluate().single.component as input<String>).onInput!('a@ejemplo.test');
      (porId<input>('panel-contrasena').evaluate().single.component as input<String>).onInput!('clave');
      await tester.click(boton('Iniciar sesión'));
      expect(registro.eventos, ['correo:a@ejemplo.test', 'contrasena:clave', 'iniciarSesion']);

      tester.pumpComponent(vista(const PanelSinSesion(entrando: true)));
      expect((boton('Entrando…').evaluate().single.component as button).disabled, isTrue);
    });
  });

  testComponents('mientras carga muestra un aviso', (tester) async {
    tester.pumpComponent(vista(const PanelCargando()));

    expect(find.text('Cargando…'), findsOneComponent);
  });

  testComponents('si falla la carga se puede reintentar o cerrar sesión', (tester) async {
    tester.pumpComponent(vista(const PanelError('No pudimos cargar las solicitudes')));

    expect(find.text('No pudimos cargar las solicitudes'), findsOneComponent);
    await tester.click(boton('Reintentar'));
    await tester.click(boton('Cerrar sesión'));
    expect(registro.eventos, ['reintentar', 'cerrarSesion']);
  });

  group('solicitudes', () {
    testComponents('tres secciones con título y cantidad, asociadas a su h2', (tester) async {
      tester.pumpComponent(
        vista(listo(aprobadas: [reserva('r9', 'Huésped Aprobado', estado: EstadoReserva.aprobada)])),
      );

      for (final (id, titulo) in [
        ('panel-pendientes', 'Pendientes (1)'),
        ('panel-aprobadas', 'Aprobadas (1)'),
        ('panel-rechazadas', 'Rechazadas (0)'),
      ]) {
        final seccion = find.byComponentPredicate((c) => c is section && c.attributes?['aria-labelledby'] == id);
        expect(seccion, findsOneComponent, reason: titulo);
        final h2s = find.byComponentPredicate((c) => c is h2 && c.id == id);
        expect(find.descendant(of: h2s, matching: find.text(titulo)), findsOneComponent);
      }
      expect(find.text('No hay solicitudes'), findsOneComponent);
    });

    testComponents('cada solicitud muestra sus datos en una lista de definiciones (criterio 4)', (tester) async {
      tester.pumpComponent(vista(listo()));

      final tarjeta = find.byType(article);
      expect(find.descendant(of: find.tag('h3'), matching: find.text('Huésped Uno')), findsOneComponent);
      for (final (termino, valor) in [
        ('Cabaña', 'Casa de Piedra'),
        ('Fechas', 'del 01/02/2027 al 06/02/2027'),
        ('Noches', '5'),
        ('Huéspedes', '6'),
        ('Contacto', 'ficticio@ejemplo.test · +593 99 000 0000'),
        ('Mensaje', 'Llegamos en la tarde.'),
      ]) {
        expect(
          find.descendant(of: tarjeta, matching: find.text(termino)),
          findsOneComponent,
          reason: termino,
        );
        expect(
          find.descendant(of: tarjeta, matching: find.text(valor)),
          findsOneComponent,
          reason: valor,
        );
      }
    });

    testComponents('sin mensaje dice "Sin mensaje"; el texto del huésped nunca es HTML', (tester) async {
      tester.pumpComponent(
        vista(
          listo(
            pendientes: [
              reserva('r1', 'Uno'),
              reserva('r2', '<b>Dos</b>', mensaje: '<script>alert(1)</script>'),
            ],
          ),
        ),
      );

      expect(find.text('Sin mensaje'), findsOneComponent);
      expect(find.text('<script>alert(1)</script>'), findsOneComponent);
      expect(find.text('<b>Dos</b>'), findsOneComponent);
      expect(find.tag('script'), findsNothing);
    });

    testComponents('las pendientes tienen "Aprobar" y "Rechazar"; las aprobadas no', (tester) async {
      tester.pumpComponent(
        vista(listo(aprobadas: [reserva('r9', 'Huésped Aprobado', estado: EstadoReserva.aprobada)])),
      );

      await tester.click(boton('Aprobar'));
      await tester.click(boton('Rechazar'));

      expect(registro.eventos, ['aprobar:r1', 'rechazar:r1']);
      expect(find.text('Aprobar'), findsOneComponent);
    });

    testComponents('el aviso de la última acción se anuncia con aria-live', (tester) async {
      tester.pumpComponent(vista(listo(aviso: 'No se puede aprobar: 01/02/2027 ya está ocupada en Casa de Piedra')));

      final aviso = find.ancestor(
        of: find.text('No se puede aprobar: 01/02/2027 ya está ocupada en Casa de Piedra'),
        matching: find.byType(div),
      );
      expect(atributosDe(aviso.first), containsPair('aria-live', 'polite'));
    });

    testComponents('"Cerrar sesión" avisa (criterio 9)', (tester) async {
      tester.pumpComponent(vista(listo()));

      await tester.click(boton('Cerrar sesión'));

      expect(registro.eventos, ['cerrarSesion']);
    });
  });

  group('confirmación (criterios 5 y 8)', () {
    final confirmacion = Confirmacion(
      accion: AccionPanel.aprobar,
      reserva: uno,
      pregunta: '¿Aprobar la reserva de Huésped Uno en Casa de Piedra del 01/02/2027 al 06/02/2027?',
    );

    testComponents('es un alertdialog modal nombrado por la pregunta', (tester) async {
      tester.pumpComponent(vista(listo(confirmacion: confirmacion)));

      final dialogo = find.byComponentPredicate((c) => c is div && c.attributes?['role'] == 'alertdialog');
      expect(atributosDe(dialogo), containsPair('aria-modal', 'true'));
      final idPregunta = atributosDe(dialogo)['aria-labelledby']!;
      final pregunta = find.byComponentPredicate((c) => c is p && c.id == idPregunta);
      expect(find.descendant(of: pregunta, matching: find.text(confirmacion.pregunta)), findsOneComponent);
    });

    testComponents('"Sí, aprobar" confirma y "Cancelar" cancela', (tester) async {
      tester.pumpComponent(vista(listo(confirmacion: confirmacion)));

      await tester.click(boton('Sí, aprobar'));
      await tester.click(boton('Cancelar'));

      expect(registro.eventos, ['confirmar', 'cancelar']);
    });

    testComponents('para rechazar el botón dice "Sí, rechazar"', (tester) async {
      tester.pumpComponent(
        vista(
          listo(
            confirmacion: Confirmacion(accion: AccionPanel.rechazar, reserva: uno, pregunta: '¿Rechazar…?'),
          ),
        ),
      );

      expect(boton('Sí, rechazar'), findsOneComponent);
    });

    testComponents('mientras procesa, los botones están desactivados', (tester) async {
      tester.pumpComponent(vista(listo(confirmacion: confirmacion, procesando: true)));

      for (final texto in ['Sí, aprobar', 'Cancelar', 'Aprobar', 'Rechazar']) {
        expect((boton(texto).evaluate().single.component as button).disabled, isTrue, reason: texto);
      }
    });
  });
}
