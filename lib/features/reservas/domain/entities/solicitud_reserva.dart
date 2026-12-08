import 'package:equatable/equatable.dart';

import '../../../../core/domain/rango_fechas.dart';

/// Una solicitud de reserva ya validada, lista para guardarse como *pendiente*.
///
/// Los textos van recortados; [correo], [telefono] y [mensaje] son `''` si el
/// huésped no los escribió (las reglas de Firestore exigen todos los campos).
class SolicitudReserva extends Equatable {
  const SolicitudReserva({
    required this.id,
    required this.cabanaId,
    required this.rango,
    required this.huespedes,
    required this.nombre,
    required this.correo,
    required this.telefono,
    required this.mensaje,
  });

  /// Lo genera el navegador al abrir el formulario: reintentar con el mismo id
  /// nunca crea una segunda solicitud (criterio 6).
  final String id;
  final String cabanaId;
  final RangoFechas rango;
  final int huespedes;
  final String nombre;
  final String correo;
  final String telefono;
  final String mensaje;

  @override
  List<Object?> get props => [id, cabanaId, rango, huespedes, nombre, correo, telefono, mensaje];
}
