import '../../../../core/domain/fecha.dart';
import '../../../../core/domain/result.dart';

/// Calendario de otra plataforma (Airbnb) con las noches que no están libres.
abstract interface class CalendarioExternoRepository {
  /// Noches reservadas o bloqueadas de [cabanaId], de cualquier fecha.
  Future<Result<Set<Fecha>>> nochesBloqueadas(String cabanaId);
}
