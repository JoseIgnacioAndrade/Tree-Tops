import '../domain/entities/precio_estadia.dart';

String _noches(int n) => n == 1 ? '1 noche' : '$n noches';

/// "$405 por 5 noches"
String textoPrecio(PrecioEstadia precio) => '\$${precio.dolares} por ${_noches(precio.noches)}';

/// "Hasta 4 huéspedes" o, si la familia aún no la confirma, "Capacidad por confirmar".
String textoCapacidad(int? capacidad) => switch (capacidad) {
  null => 'Capacidad por confirmar',
  1 => 'Hasta 1 huésped',
  final n => 'Hasta $n huéspedes',
};

/// "Estadía mínima: 5 noches"
String textoEstadiaMinima(int noches) => 'Estadía mínima: ${_noches(noches)}';
