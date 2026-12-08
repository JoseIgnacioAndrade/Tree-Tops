import 'package:equatable/equatable.dart';

import '../../../../core/domain/imagen.dart';
import 'precio_estadia.dart';

/// Una cabaña del lodge (spec 002).
class Cabana extends Equatable {
  Cabana({
    required this.id,
    required this.nombre,
    required this.descripcion,
    required this.capacidad,
    required List<String> comodidades,
    required this.precio,
    required this.estadiaMinimaNoches,
    required List<Imagen> fotos,
    required this.metaDescripcion,
    this.airbnb,
    this.ubicacion,
  }) : comodidades = List.unmodifiable(comodidades),
       fotos = List.unmodifiable(fotos) {
    if (!_slug.hasMatch(id)) {
      throw ArgumentError.value(id, 'id', 'Debe ser un slug: minúsculas, números y guiones');
    }
    if (fotos.isEmpty) throw ArgumentError.value(fotos, 'fotos', 'Debe haber al menos una foto');
    if (estadiaMinimaNoches < 1) {
      throw ArgumentError.value(estadiaMinimaNoches, 'estadiaMinimaNoches', 'Debe ser al menos 1');
    }
    if (airbnb != null && airbnb!.scheme != 'https') {
      throw ArgumentError.value(airbnb, 'airbnb', 'Debe ser un enlace https');
    }
  }

  static final _slug = RegExp(r'^[a-z0-9]+(-[a-z0-9]+)*$');

  /// Se usa en la URL: `/cabanas/<id>`.
  final String id;
  final String nombre;
  final String descripcion;

  /// Máximo de huéspedes; `null` mientras la familia no lo confirme.
  final int? capacidad;
  final List<String> comodidades;
  final PrecioEstadia precio;
  final int estadiaMinimaNoches;
  final List<Imagen> fotos;
  final String metaDescripcion;

  /// Página pública de la cabaña en Airbnb (spec 008); `null` si no tiene.
  /// No es el enlace secreto del calendario (spec 007).
  final Uri? airbnb;

  /// Ubicación aproximada, por ejemplo "Alangasí, Quito, Ecuador" (spec 010);
  /// `null` si no se publica.
  final String? ubicacion;

  @override
  List<Object?> get props => [
    id,
    nombre,
    descripcion,
    capacidad,
    comodidades,
    precio,
    estadiaMinimaNoches,
    fotos,
    metaDescripcion,
    airbnb,
    ubicacion,
  ];
}
