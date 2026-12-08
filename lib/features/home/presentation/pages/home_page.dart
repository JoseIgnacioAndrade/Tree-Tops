import 'package:jaspr/dom.dart';
import 'package:jaspr/server.dart';

import '../../domain/usecases/obtener_contenido_home.dart';
import '../components/hero_section.dart';

/// Página `/`. Se construye solo en el pre-render (servidor): carga el
/// contenido con el caso de uso y define el título y la descripción para buscadores.
class HomePage extends AsyncStatelessComponent {
  const HomePage({required this.obtenerContenido, super.key});

  final ObtenerContenidoHome obtenerContenido;

  @override
  Future<Component> build(BuildContext context) async {
    final contenido = await obtenerContenido();
    return main_([
      Document.head(title: contenido.seo.titulo, meta: {'description': contenido.seo.descripcion}),
      HeroSection(contenido: contenido),
    ]);
  }
}
