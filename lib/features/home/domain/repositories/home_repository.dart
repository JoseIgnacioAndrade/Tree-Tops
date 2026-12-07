import '../entities/contenido_home.dart';

/// Fuente del contenido de la página de inicio.
abstract interface class HomeRepository {
  Future<ContenidoHome> obtenerContenido();
}
