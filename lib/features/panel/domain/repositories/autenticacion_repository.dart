import '../../../../core/domain/result.dart';
import '../entities/sesion_familia.dart';

/// Inicio de sesión con correo y contraseña.
abstract interface class AutenticacionRepository {
  /// [Exito] con la sesión, o `CredencialesInvalidas`, `DemasiadosIntentos`, `SinConexion`…
  Future<Result<SesionFamilia>> iniciarSesion(String correo, String contrasena);
}
