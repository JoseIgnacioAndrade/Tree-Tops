import '../../../core/data/firestore_rest_client.dart';
import '../../../core/domain/result.dart';
import '../domain/entities/solicitud_reserva.dart';
import '../domain/repositories/reserva_repository.dart';

/// Guarda las solicitudes en `reservas/<id>` (Firestore). Los campos y sus
/// límites coinciden con `firestore.rules`.
class ReservaRepositoryFirestore implements ReservaRepository {
  const ReservaRepositoryFirestore(this._cliente);

  final FirestoreRestClient _cliente;

  @override
  Future<Result<void>> crear(SolicitudReserva solicitud) => _cliente.crearDocumento(
    'reservas/${solicitud.id}',
    {
      'cabanaId': solicitud.cabanaId,
      'llegada': solicitud.rango.llegada.toString(),
      'salida': solicitud.rango.salida.toString(),
      'huespedes': solicitud.huespedes,
      'nombre': solicitud.nombre,
      'correo': solicitud.correo,
      'telefono': solicitud.telefono,
      'mensaje': solicitud.mensaje,
      'estado': 'pendiente',
    },
    marcasDeTiempoDelServidor: ['creadaEn'],
  );
}
