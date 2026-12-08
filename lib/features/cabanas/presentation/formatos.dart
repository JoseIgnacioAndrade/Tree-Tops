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

/// Búsqueda de [lugar] en Google Maps (formato documentado "Maps URLs", sin
/// clave de API). Spec 010.
String urlMapa(String lugar) => 'https://www.google.com/maps/search/?api=1&query=${Uri.encodeComponent(lugar)}';

/// "Alangasí, Quito, Ecuador" → "Alangasí, Quito" (para las tarjetas).
String textoUbicacionCorta(String ubicacion) {
  final partes = ubicacion.split(',').map((p) => p.trim()).toList();
  return partes.length > 2 ? partes.take(2).join(', ') : ubicacion;
}
