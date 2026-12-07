import 'package:equatable/equatable.dart';

import '../../../cabanas/domain/entities/precio_estadia.dart';

/// Lo que el formulario de reserva necesita saber de una cabaña (spec 004).
///
/// Es un resumen de `Cabana` (spec 002) que viaja al navegador sin fotos ni textos largos.
class CabanaReservable extends Equatable {
  const CabanaReservable({
    required this.id,
    required this.nombre,
    required this.capacidad,
    required this.precio,
    required this.estadiaMinimaNoches,
  });

  final String id;
  final String nombre;

  /// Máximo de huéspedes; `null` mientras la familia no lo confirme.
  final int? capacidad;
  final PrecioEstadia precio;
  final int estadiaMinimaNoches;

  @override
  List<Object?> get props => [id, nombre, capacidad, precio, estadiaMinimaNoches];
}
