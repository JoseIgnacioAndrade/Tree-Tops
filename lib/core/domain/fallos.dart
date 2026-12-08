import 'fecha.dart';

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

/// Correo o contraseña incorrectos (nunca se dice cuál de los dos).
final class CredencialesInvalidas extends FalloApp {
  const CredencialesInvalidas();
}

/// Demasiados intentos fallidos de inicio de sesión: hay que esperar.
final class DemasiadosIntentos extends FalloApp {
  const DemasiadosIntentos();
}

/// La cuenta inició sesión pero no tiene permiso (no es de la familia).
final class SinAcceso extends FalloApp {
  const SinAcceso();
}

/// El token de la sesión venció (dura una hora): hay que volver a entrar.
final class SesionExpirada extends FalloApp {
  const SesionExpirada();
}

/// Al aprobar, alguna noche ya estaba ocupada. [noches] son las ocupadas
/// (puede estar vacío si no se pudieron consultar).
final class NochesOcupadas extends FalloApp {
  const NochesOcupadas(this.noches);

  final Set<Fecha> noches;
}

/// Falló una precondición de un `commit` (un documento ya existía o no
/// existía). Lo produce la capa de datos; cada repositorio lo traduce a un
/// fallo de su dominio (doble envío en la 004, [NochesOcupadas] en la 005).
final class PrecondicionFallida extends FalloApp {
  const PrecondicionFallida();
}
