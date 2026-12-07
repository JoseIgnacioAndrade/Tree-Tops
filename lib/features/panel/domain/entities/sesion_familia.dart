import 'package:equatable/equatable.dart';

/// Sesión iniciada en el panel. Vive solo en memoria (spec 005).
class SesionFamilia extends Equatable {
  const SesionFamilia({required this.uid, required this.token});

  final String uid;

  /// Credencial opaca para la capa de datos (el `idToken` de Firebase Auth).
  final String token;

  @override
  List<Object?> get props => [uid, token];

  /// Nunca muestra el token (por ejemplo, en registros).
  @override
  String toString() => 'SesionFamilia($uid)';
}
