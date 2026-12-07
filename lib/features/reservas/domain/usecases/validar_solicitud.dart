import '../entities/datos_solicitud.dart';

/// Revisa lo que escribió el huésped (spec 004, criterios 2, 3 y 4).
///
/// Devuelve campo → mensaje; vacío si todo es válido. Los límites coinciden con
/// los de `firestore.rules`.
class ValidarSolicitud {
  const ValidarSolicitud();

  static const maxNombre = 80;
  static const maxCorreo = 120;
  static const maxTelefono = 20;
  static const maxMensaje = 500;

  /// Tope general cuando la capacidad de la cabaña no está confirmada (igual que en las reglas).
  static const maxHuespedes = 20;

  static final _correo = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');
  static final _telefono = RegExp(r'^\+?[0-9][0-9 ]{6,}$');

  Map<CampoReserva, String> call(DatosSolicitud datos, {required int? capacidad}) {
    final nombre = datos.nombre.trim();
    final correo = datos.correo.trim();
    final telefono = datos.telefono.trim();
    final huespedes = datos.huespedes.trim();

    return {
      if (nombre.isEmpty)
        CampoReserva.nombre: 'Escribe tu nombre'
      else if (nombre.length > maxNombre)
        CampoReserva.nombre: 'El nombre puede tener hasta $maxNombre caracteres',
      if (correo.isEmpty && telefono.isEmpty)
        CampoReserva.correo: 'Escribe un correo o un teléfono'
      else if (correo.isNotEmpty && (correo.length > maxCorreo || !_correo.hasMatch(correo)))
        CampoReserva.correo: 'Escribe un correo válido',
      if (telefono.isNotEmpty && (telefono.length > maxTelefono || !_telefono.hasMatch(telefono)))
        CampoReserva.telefono: 'Escribe un teléfono válido',
      CampoReserva.huespedes: ?_errorHuespedes(huespedes, capacidad),
      if (datos.mensaje.trim().length > maxMensaje)
        CampoReserva.mensaje: 'El mensaje puede tener hasta $maxMensaje caracteres',
    };
  }

  static String? _errorHuespedes(String texto, int? capacidad) {
    if (texto.isEmpty) return 'Escribe cuántos huéspedes vienen';
    final cantidad = int.tryParse(texto);
    if (cantidad == null || cantidad < 1) return 'Escribe un número de huéspedes válido';
    if (capacidad == null) {
      return cantidad > maxHuespedes ? 'Escribe un número de huéspedes válido' : null;
    }
    if (cantidad > capacidad) {
      return 'Esta cabaña admite hasta ${capacidad == 1 ? '1 huésped' : '$capacidad huéspedes'}';
    }
    return null;
  }
}
