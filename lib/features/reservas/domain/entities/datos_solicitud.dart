import 'package:equatable/equatable.dart';

/// Campos del formulario de reserva, en el orden en que aparecen.
enum CampoReserva { nombre, correo, telefono, huespedes, mensaje }

/// Lo que el huésped escribió en el formulario, tal cual (sin validar).
class DatosSolicitud extends Equatable {
  const DatosSolicitud({
    this.nombre = '',
    this.correo = '',
    this.telefono = '',
    this.huespedes = '',
    this.mensaje = '',
  });

  final String nombre;
  final String correo;
  final String telefono;

  /// Texto, porque el huésped puede escribir algo que no es un número.
  final String huespedes;
  final String mensaje;

  String valor(CampoReserva campo) => switch (campo) {
    CampoReserva.nombre => nombre,
    CampoReserva.correo => correo,
    CampoReserva.telefono => telefono,
    CampoReserva.huespedes => huespedes,
    CampoReserva.mensaje => mensaje,
  };

  /// Copia con [campo] cambiado a [valor].
  DatosSolicitud con(CampoReserva campo, String valor) => DatosSolicitud(
    nombre: campo == CampoReserva.nombre ? valor : nombre,
    correo: campo == CampoReserva.correo ? valor : correo,
    telefono: campo == CampoReserva.telefono ? valor : telefono,
    huespedes: campo == CampoReserva.huespedes ? valor : huespedes,
    mensaje: campo == CampoReserva.mensaje ? valor : mensaje,
  );

  @override
  List<Object?> get props => [nombre, correo, telefono, huespedes, mensaje];
}
