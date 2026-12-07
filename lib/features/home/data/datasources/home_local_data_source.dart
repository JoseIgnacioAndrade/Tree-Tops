import 'dart:io';

import '../models/contenido_home_model.dart';

/// Lee `content/home.json` del disco. Solo se usa durante el pre-render
/// (servidor), nunca en el navegador.
class HomeLocalDataSource {
  const HomeLocalDataSource([this.ruta = 'content/home.json']);

  final String ruta;

  Future<ContenidoHomeModel> leer() async {
    final fuente = await File(ruta).readAsString();
    return ContenidoHomeModel.fromJsonString(fuente);
  }
}
