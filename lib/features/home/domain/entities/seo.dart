import 'package:equatable/equatable.dart';

/// Metadatos de una página para buscadores.
class Seo extends Equatable {
  const Seo({required this.titulo, required this.descripcion});

  final String titulo;
  final String descripcion;

  @override
  List<Object?> get props => [titulo, descripcion];
}
