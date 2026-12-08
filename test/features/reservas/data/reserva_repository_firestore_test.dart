import 'package:mocktail/mocktail.dart';
import 'package:test/test.dart';
import 'package:tree_tops_web/core/data/firestore_rest_client.dart';
import 'package:tree_tops_web/core/domain/fallos.dart';
import 'package:tree_tops_web/core/domain/fecha.dart';
import 'package:tree_tops_web/core/domain/rango_fechas.dart';
import 'package:tree_tops_web/core/domain/result.dart';
import 'package:tree_tops_web/features/reservas/data/reserva_repository_firestore.dart';
import 'package:tree_tops_web/features/reservas/domain/entities/solicitud_reserva.dart';

class _ClienteMock extends Mock implements FirestoreRestClient {}

final solicitud = SolicitudReserva(
  id: 'id-ficticio',
  cabanaId: 'casa-del-arbol',
  rango: RangoFechas(llegada: Fecha(2027, 1, 20), salida: Fecha(2027, 1, 25)),
  huespedes: 2,
  nombre: 'Huésped Ficticio',
  correo: 'huesped@ejemplo.test',
  telefono: '',
  mensaje: '',
);

void main() {
  late _ClienteMock cliente;

  setUp(() {
    cliente = _ClienteMock();
    when(
      () => cliente.crearDocumento(any(), any(), marcasDeTiempoDelServidor: any(named: 'marcasDeTiempoDelServidor')),
    ).thenAnswer((_) async => const Exito(null));
  });

  test('guarda la solicitud como pendiente en reservas/<id>, con fecha del servidor', () async {
    final resultado = await ReservaRepositoryFirestore(cliente).crear(solicitud);

    expect(resultado, isA<Exito<void>>());
    verify(
      () => cliente.crearDocumento(
        'reservas/id-ficticio',
        {
          'cabanaId': 'casa-del-arbol',
          'llegada': '2027-01-20',
          'salida': '2027-01-25',
          'huespedes': 2,
          'nombre': 'Huésped Ficticio',
          'correo': 'huesped@ejemplo.test',
          'telefono': '',
          'mensaje': '',
          'estado': 'pendiente',
        },
        marcasDeTiempoDelServidor: ['creadaEn'],
      ),
    ).called(1);
  });

  test('propaga el fallo del cliente', () async {
    when(
      () => cliente.crearDocumento(any(), any(), marcasDeTiempoDelServidor: any(named: 'marcasDeTiempoDelServidor')),
    ).thenAnswer((_) async => const Fallo(SinConexion()));

    final resultado = await ReservaRepositoryFirestore(cliente).crear(solicitud);

    expect((resultado as Fallo).error, isA<SinConexion>());
  });
}
