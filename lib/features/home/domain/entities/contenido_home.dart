import 'package:equatable/equatable.dart';

import '../../../../core/domain/imagen.dart';
import '../../../../core/domain/seo.dart';

/// Contenido de la página de inicio (spec 001).
class ContenidoHome extends Equatable {
  const ContenidoHome({
    required this.titulo,
    required this.frase,
    required this.presentacion,
    required this.ubicacion,
    required this.imagenPrincipal,
    required this.textoBotonReserva,
    required this.seo,
  });

  final String titulo;
  final String frase;
  final String presentacion;
  final String ubicacion;
  final Imagen imagenPrincipal;
  final String textoBotonReserva;
  final Seo seo;

  @override
  List<Object?> get props => [titulo, frase, presentacion, ubicacion, imagenPrincipal, textoBotonReserva, seo];
}
