import 'dart:io';

import '../models/catalogo_cabanas_model.dart';

/// Lee `content/cabanas.json` del disco. Solo se usa durante el pre-render.
class CabanasLocalDataSource {
  const CabanasLocalDataSource([this.ruta = 'content/cabanas.json']);

  final String ruta;

  Future<CatalogoCabanasModel> leer() async => CatalogoCabanasModel.fromJsonString(await File(ruta).readAsString());
}
