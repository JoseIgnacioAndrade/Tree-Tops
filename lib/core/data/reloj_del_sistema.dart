import '../domain/fecha.dart';
import '../domain/reloj.dart';

/// La fecha local del dispositivo (en el navegador, la del huésped).
class RelojDelSistema implements Reloj {
  const RelojDelSistema();

  @override
  Fecha hoy() => Fecha.desde(DateTime.now());
}
