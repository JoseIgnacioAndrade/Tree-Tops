import 'package:equatable/equatable.dart';

/// Lo que cambió al sincronizar una cabaña: solo cantidades, nunca datos de huéspedes.
class ResumenSincronizacion extends Equatable {
  const ResumenSincronizacion(this.cabanaId, {required this.agregadas, required this.liberadas});

  final String cabanaId;
  final int agregadas;
  final int liberadas;

  @override
  List<Object?> get props => [cabanaId, agregadas, liberadas];

  @override
  String toString() => '$cabanaId: $agregadas noches ocupadas, $liberadas liberadas';
}
