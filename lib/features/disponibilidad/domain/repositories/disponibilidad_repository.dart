import '../../../../core/domain/fecha.dart';
import '../../../../core/domain/mes.dart';
import '../../../../core/domain/result.dart';

/// Fuente de las noches ocupadas (reservas aprobadas).
abstract interface class DisponibilidadRepository {
  Future<Result<Set<Fecha>>> nochesOcupadas(String cabanaId, Mes mes);
}
