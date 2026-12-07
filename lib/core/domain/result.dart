import 'fallos.dart';

/// Resultado de una operación que puede fallar (red, datos): obliga a quien
/// lo recibe a manejar los dos casos. Ver docs/arquitectura.md §2.1.
sealed class Result<T> {
  const Result();
}

final class Exito<T> extends Result<T> {
  const Exito(this.valor);

  final T valor;
}

final class Fallo<T> extends Result<T> {
  const Fallo(this.error);

  final FalloApp error;
}
