/// Fallos esperables que la interfaz debe saber mostrar.
sealed class FalloApp {
  const FalloApp();
}

/// No se pudo contactar al servidor (sin red, tiempo de espera agotado).
final class SinConexion extends FalloApp {
  const SinConexion();
}

/// El servidor respondió algo inesperado (error 5xx, formato desconocido).
final class ErrorInesperado extends FalloApp {
  const ErrorInesperado([this.detalle = '']);

  /// Para registros; nunca se muestra tal cual al usuario.
  final String detalle;
}

/// Las fechas pedidas se ocuparon (otra reserva se aprobó antes).
final class FechasNoDisponibles extends FalloApp {
  const FechasNoDisponibles();
}

/// Los datos no pasaron la validación del dominio. [errores]: campo → mensaje
/// para mostrar junto a ese campo (por ejemplo `CampoReserva.nombre`).
final class DatosInvalidos extends FalloApp {
  const DatosInvalidos(this.errores);

  final Map<Enum, String> errores;
}
