import 'package:equatable/equatable.dart';

/// Imagen del sitio. Toda imagen debe tener un texto alternativo
/// (accesibilidad, constitución punto 9).
class Imagen extends Equatable {
  Imagen({required this.ruta, required this.alt}) {
    if (alt.trim().isEmpty) {
      throw ArgumentError.value(alt, 'alt', 'El texto alternativo no puede estar vacío');
    }
  }

  final String ruta;
  final String alt;

  @override
  List<Object?> get props => [ruta, alt];
}
