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
