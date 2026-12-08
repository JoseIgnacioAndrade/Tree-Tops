import 'package:jaspr/dom.dart';
import 'package:jaspr_test/jaspr_test.dart';
import 'package:tree_tops_web/core/domain/fecha.dart';
import 'package:tree_tops_web/core/domain/rango_fechas.dart';
import 'package:tree_tops_web/features/cabanas/domain/entities/precio_estadia.dart';
import 'package:tree_tops_web/features/reservas/domain/entities/cabana_reservable.dart';
import 'package:tree_tops_web/features/reservas/domain/entities/datos_solicitud.dart';
import 'package:tree_tops_web/features/reservas/domain/entities/parametros_reserva.dart';
import 'package:tree_tops_web/features/reservas/domain/entities/solicitud_reserva.dart';
import 'package:tree_tops_web/features/reservas/presentation/components/formulario_reserva_view.dart';
import 'package:tree_tops_web/features/reservas/presentation/formulario_reserva_view_model.dart';

final casaDelArbol = CabanaReservable(
  id: 'casa-del-arbol',
  nombre: 'Casa del Árbol',
  capacidad: 4,
  precio: PrecioEstadia(dolares: 405, noches: 5),
  estadiaMinimaNoches: 5,
);

EstadiaElegida estadia(String llegada, String salida) => EstadiaElegida(
  cabana: casaDelArbol,
  rango: RangoFechas(llegada: Fecha.parse(llegada), salida: Fecha.parse(salida)),
);

final cincoNoches = estadia('2027-01-20', '2027-01-25');

FormularioEditando editando({
  EstadiaElegida? estadia,
  DatosSolicitud datos = const DatosSolicitud(),
  Map<CampoReserva, String> errores = const {},
  bool enviando = false,
  AvisoEnvio? aviso,
}) => FormularioEditando(
  estadia: estadia ?? cincoNoches,
  datos: datos,
  errores: errores,
  enviando: enviando,
  aviso: aviso,
);

Finder campo(String id) =>
    find.byComponentPredicate((c) => (c is input && c.id == id) || (c is textarea && c.id == id));

Finder etiqueta(String texto) => find.ancestor(of: find.text(texto), matching: find.byType(label));

Finder boton(String texto) => find.ancestor(of: find.text(texto), matching: find.byType(button));

Finder enlace(String texto) => find.ancestor(of: find.text(texto), matching: find.byType(a));

Map<String, String> atributos(Finder finder) => switch (finder.evaluate().single.component) {
  final input c => c.attributes ?? const {},
  final textarea c => c.attributes ?? const {},
  _ => const {},
};

void main() {
  FormularioReservaView vista(
    EstadoFormulario estado, {
    void Function(CampoReserva, String)? alCambiar,
    void Function()? alEnviar,
  }) => FormularioReservaView(estado: estado, alCambiar: alCambiar ?? (_, _) {}, alEnviar: alEnviar ?? () {});

  testComponents('mientras carga muestra un aviso', (tester) async {
    tester.pumpComponent(vista(const FormularioCargando()));

    expect(find.text('Cargando…'), findsOneComponent);
  });

  testComponents('sin parámetros pide elegir cabaña y fechas, con enlace a Cabañas (criterio 9)', (tester) async {
    tester.pumpComponent(vista(const FormularioSinParametros()));

    expect(find.text('Elige primero una cabaña y tus fechas'), findsOneComponent);
    expect((enlace('Cabañas').evaluate().single.component as a).href, '/cabanas');
    expect(find.byType(form), findsNothing);
  });

  testComponents('muestra el resumen de la estadía con el precio de referencia (criterio 1)', (tester) async {
    tester.pumpComponent(vista(editando()));

    expect(find.text('Casa del Árbol'), findsOneComponent);
    expect(find.text('5 noches: del 20/01/2027 al 25/01/2027'), findsOneComponent);
    expect(find.text(r'$405 por 5 noches'), findsOneComponent);
    expect(find.text('Hasta 4 huéspedes'), findsOneComponent);
    expect(find.text('La familia te confirmará el precio total'), findsNothing);
  });

  testComponents('con más noches que las del precio avisa que la familia confirmará el total', (tester) async {
    tester.pumpComponent(vista(editando(estadia: estadia('2027-01-20', '2027-01-27'))));

    expect(find.text('7 noches: del 20/01/2027 al 27/01/2027'), findsOneComponent);
    expect(find.text('La familia te confirmará el precio total'), findsOneComponent);
  });

  testComponents('cada campo tiene su etiqueta asociada (criterio 1)', (tester) async {
    tester.pumpComponent(vista(editando()));

    const campos = {
      'Nombre': 'reserva-nombre',
      'Correo electrónico': 'reserva-correo',
      'Teléfono': 'reserva-telefono',
      'Número de huéspedes': 'reserva-huespedes',
      'Mensaje (opcional)': 'reserva-mensaje',
    };
    for (final MapEntry(key: texto, value: id) in campos.entries) {
      expect((etiqueta(texto).evaluate().single.component as label).htmlFor, id, reason: texto);
      expect(campo(id), findsOneComponent, reason: texto);
    }
  });

  testComponents('muestra lo escrito en cada campo', (tester) async {
    tester.pumpComponent(
      vista(
        editando(
          datos: const DatosSolicitud(nombre: 'Ana', mensaje: 'Hola'),
        ),
      ),
    );

    expect((campo('reserva-nombre').evaluate().single.component as input).value, 'Ana');
    expect(find.descendant(of: campo('reserva-mensaje'), matching: find.text('Hola')), findsOneComponent);
  });

  testComponents('cada error aparece junto a su campo y queda asociado (criterios 2 a 4)', (tester) async {
    tester.pumpComponent(
      vista(
        editando(
          errores: {
            CampoReserva.nombre: 'Escribe tu nombre',
            CampoReserva.huespedes: 'Esta cabaña admite hasta 4 huéspedes',
          },
        ),
      ),
    );

    expect(atributos(campo('reserva-nombre')), containsPair('aria-invalid', 'true'));
    expect(atributos(campo('reserva-nombre')), containsPair('aria-describedby', 'reserva-nombre-error'));
    final error = find.byComponentPredicate((c) => c is p && c.id == 'reserva-nombre-error');
    expect(find.descendant(of: error, matching: find.text('Escribe tu nombre')), findsOneComponent);
    expect(find.text('Esta cabaña admite hasta 4 huéspedes'), findsOneComponent);
    expect(atributos(campo('reserva-correo')), isNot(contains('aria-invalid')));
  });

  testComponents('al escribir avisa el campo y el valor', (tester) async {
    final cambios = <(CampoReserva, String)>[];
    tester.pumpComponent(vista(editando(), alCambiar: (campo, valor) => cambios.add((campo, valor))));

    (campo('reserva-nombre').evaluate().single.component as input<String>).onInput!('Ana');
    (campo('reserva-mensaje').evaluate().single.component as textarea).onInput!('Hola');

    expect(cambios, [(CampoReserva.nombre, 'Ana'), (CampoReserva.mensaje, 'Hola')]);
  });

  testComponents('el botón submit envía (también con Enter, por el envío implícito de HTML)', (tester) async {
    var envios = 0;
    tester.pumpComponent(vista(editando(), alEnviar: () => envios++));

    await tester.click(boton('Enviar solicitud'));

    expect(envios, 1);
    expect((boton('Enviar solicitud').evaluate().single.component as button).type, ButtonType.submit);
  });

  testComponents('mientras envía el botón dice "Enviando…" y está desactivado (criterio 6)', (tester) async {
    tester.pumpComponent(vista(editando(enviando: true)));

    expect((boton('Enviando…').evaluate().single.component as button).disabled, isTrue);
    expect(find.text('Enviar solicitud'), findsNothing);
  });

  testComponents('sin conexión muestra el aviso para reintentar (criterio 7)', (tester) async {
    tester.pumpComponent(vista(editando(aviso: AvisoEnvio.noSeEnvio)));

    expect(find.text('No pudimos enviar tu solicitud. Inténtalo de nuevo'), findsOneComponent);
    expect((boton('Enviar solicitud').evaluate().single.component as button).disabled, isFalse);
  });

  testComponents('fechas ocupadas: aviso y enlace para elegir otras (criterio 8)', (tester) async {
    tester.pumpComponent(vista(editando(aviso: AvisoEnvio.fechasNoDisponibles)));

    expect(find.text('Esas fechas ya no están disponibles'), findsOneComponent);
    expect(
      (enlace('Elegir otras fechas').evaluate().single.component as a).href,
      '/cabanas/casa-del-arbol#disponibilidad',
    );
  });

  testComponents('al enviarse muestra la confirmación con el resumen (criterio 5)', (tester) async {
    final solicitud = SolicitudReserva(
      id: 'id-ficticio',
      cabanaId: 'casa-del-arbol',
      rango: cincoNoches.rango,
      huespedes: 2,
      nombre: 'Huésped Ficticio',
      correo: 'huesped@ejemplo.test',
      telefono: '',
      mensaje: '',
    );
    tester.pumpComponent(vista(FormularioEnviado(estadia: cincoNoches, solicitud: solicitud)));

    expect(find.text('¡Solicitud enviada!'), findsOneComponent);
    expect(find.text('La familia revisará tu solicitud y te contactará'), findsOneComponent);
    expect(find.text('Casa del Árbol'), findsOneComponent);
    expect(find.text('5 noches: del 20/01/2027 al 25/01/2027'), findsOneComponent);
    expect(find.text('2 huéspedes'), findsOneComponent);
    expect(find.byType(form), findsNothing);
  });
}
