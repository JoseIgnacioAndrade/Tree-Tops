import '../../../../core/domain/fallos.dart';
import '../../../../core/domain/result.dart';
import '../entities/sesion_familia.dart';
import '../repositories/autenticacion_repository.dart';
import '../repositories/panel_repository.dart';

/// Inicia sesión y comprueba que la cuenta sea de la familia (criterios 1 a 3).
class IniciarSesionFamilia {
  const IniciarSesionFamilia({required AutenticacionRepository autenticacion, required PanelRepository panel})
    : _autenticacion = autenticacion,
      _panel = panel;

  final AutenticacionRepository _autenticacion;
  final PanelRepository _panel;

  Future<Result<SesionFamilia>> call({required String correo, required String contrasena}) async {
    final correoLimpio = correo.trim();
    if (correoLimpio.isEmpty || contrasena.isEmpty) return const Fallo(CredencialesInvalidas());

    final SesionFamilia sesion;
    switch (await _autenticacion.iniciarSesion(correoLimpio, contrasena)) {
      case Exito(:final valor):
        sesion = valor;
      case Fallo(:final error):
        return Fallo(error);
    }
    return switch (await _panel.esFamilia(sesion)) {
      Exito(valor: true) => Exito(sesion),
      Exito(valor: false) => const Fallo(SinAcceso()),
      Fallo(:final error) => Fallo(error),
    };
  }
}
