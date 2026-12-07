import 'package:equatable/equatable.dart';

/// Precio de referencia de una estadía, por ejemplo "$405 por 5 noches".
class PrecioEstadia extends Equatable {
  PrecioEstadia({required this.dolares, required this.noches}) {
    if (dolares <= 0) throw ArgumentError.value(dolares, 'dolares', 'Debe ser mayor que 0');
    if (noches <= 0) throw ArgumentError.value(noches, 'noches', 'Debe ser mayor que 0');
  }

  final int dolares;
  final int noches;

  @override
  List<Object?> get props => [dolares, noches];
}
