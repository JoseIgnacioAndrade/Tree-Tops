import '../entities/contenido_home.dart';
import '../repositories/home_repository.dart';

/// Obtiene el contenido de la página de inicio.
///
/// Se ejecuta solo durante el pre-render: si el contenido falta o está mal
/// formado, el error se propaga y el build falla (ver plan 001).
class ObtenerContenidoHome {
  const ObtenerContenidoHome(this._repositorio);

  final HomeRepository _repositorio;

  Future<ContenidoHome> call() => _repositorio.obtenerContenido();
}
