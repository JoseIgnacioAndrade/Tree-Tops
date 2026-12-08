import '../../../../core/domain/fecha.dart';
import '../../../../core/domain/result.dart';
import '../entities/reserva_gestionada.dart';
import '../entities/sesion_familia.dart';

/// Datos del panel. Todas las operaciones van con la [SesionFamilia]: las
/// reglas de Firestore deciden qué puede hacer (spec 005).
abstract interface class PanelRepository {
  /// ¿La cuenta de [sesion] es de la familia (existe `admins/{uid}`)?
  Future<Result<bool>> esFamilia(SesionFamilia sesion);

  Future<Result<List<ReservaGestionada>>> listar(SesionFamilia sesion, EstadoReserva estado);

  /// Aprueba [reserva] y ocupa sus noches **en un solo commit atómico**. Si
  /// alguna noche ya estaba ocupada no cambia nada y devuelve `NochesOcupadas`
  /// (con el conjunto vacío: el caso de uso consulta cuáles).
  Future<Result<void>> aprobar(SesionFamilia sesion, ReservaGestionada reserva);

  Future<Result<void>> rechazar(SesionFamilia sesion, ReservaGestionada reserva);

  /// Cuáles de [noches] están ocupadas en [cabanaId].
  Future<Result<Set<Fecha>>> nochesOcupadas(String cabanaId, List<Fecha> noches);
}
