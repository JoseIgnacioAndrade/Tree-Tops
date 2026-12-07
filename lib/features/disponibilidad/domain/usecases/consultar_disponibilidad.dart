import '../../../../core/domain/fecha.dart';
import '../../../../core/domain/mes.dart';
import '../../../../core/domain/result.dart';
import '../repositories/disponibilidad_repository.dart';

/// Noches ocupadas de una cabaña en un mes. Corre en el navegador.
class ConsultarDisponibilidad {
  const ConsultarDisponibilidad(this._repositorio);

  final DisponibilidadRepository _repositorio;

  Future<Result<Set<Fecha>>> call(String cabanaId, Mes mes) => _repositorio.nochesOcupadas(cabanaId, mes);
}
