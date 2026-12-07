import 'fecha.dart';

/// Da la fecha de hoy. Se inyecta para que la lógica no dependa del día real
/// (pruebas con fecha fija).
abstract interface class Reloj {
  Fecha hoy();
}
