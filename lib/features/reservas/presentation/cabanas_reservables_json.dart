import 'dart:convert';

import '../../cabanas/domain/entities/catalogo_cabanas.dart';
import '../../cabanas/domain/entities/precio_estadia.dart';
import '../domain/entities/cabana_reservable.dart';

/// Resume el catálogo para el formulario `@client` de `/reservar`.
///
/// Los parámetros de un `@client` se escriben en el HTML, así que viajan como
/// un solo texto JSON y solo con lo necesario (sin fotos ni descripciones).
String cabanasReservablesAJson(CatalogoCabanas catalogo) => jsonEncode([
  for (final cabana in catalogo.cabanas)
    {
      'id': cabana.id,
      'nombre': cabana.nombre,
      'capacidad': cabana.capacidad,
      'precioDolares': cabana.precio.dolares,
      'precioNoches': cabana.precio.noches,
      'estadiaMinimaNoches': cabana.estadiaMinimaNoches,
    },
]);

/// Lee lo que escribió [cabanasReservablesAJson]. Si el texto no es válido
/// devuelve una lista vacía: el formulario pedirá elegir cabaña (criterio 9).
List<CabanaReservable> cabanasReservablesDesdeJson(String texto) {
  try {
    return [
      for (final c in jsonDecode(texto) as List<dynamic>)
        CabanaReservable(
          id: c['id'] as String,
          nombre: c['nombre'] as String,
          capacidad: c['capacidad'] as int?,
          precio: PrecioEstadia(dolares: c['precioDolares'] as int, noches: c['precioNoches'] as int),
          estadiaMinimaNoches: c['estadiaMinimaNoches'] as int,
        ),
    ];
  } on Object {
    return const [];
  }
}
