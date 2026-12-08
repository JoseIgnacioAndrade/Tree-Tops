import 'package:jaspr/dom.dart';
import 'package:jaspr/server.dart';

import '../../../../core/domain/contenido.dart';
import '../../../cabanas/domain/entities/catalogo_cabanas.dart';
import '../../domain/usecases/obtener_contenido_home.dart';
import '../components/hero_section.dart';
import '../components/secciones_inicio.dart';

/// Página `/`. Se construye solo en el pre-render (servidor): carga el
/// contenido con el caso de uso, recibe el [catalogo] ya cargado (como
/// `CabanasPage`) y define el título y la descripción para buscadores.
class HomePage extends AsyncStatelessComponent {
  const HomePage({required this.obtenerContenido, required this.catalogo, super.key});

  final ObtenerContenidoHome obtenerContenido;
  final CatalogoCabanas catalogo;

  @override
  Future<Component> build(BuildContext context) async {
    final contenido = await obtenerContenido();
    return main_(classes: 'inicio', [
      Document.head(title: contenido.seo.titulo, meta: {'description': contenido.seo.descripcion}),
      HeroSection(
        contenido: contenido,
        // La portada rota entre la primera foto de cada cabaña (spec 006, criterio 9).
        fotos: [
          for (final cabana in catalogo.cabanas)
            if (cabana.fotos.isNotEmpty) cabana.fotos.first,
        ],
        datos: datosDelLodge(
          ubicacion: contenido.ubicacion,
          fraseEsPendiente: esPendiente(contenido.frase),
          catalogo: catalogo,
        ),
      ),
      PresentacionLodge(titulo: contenido.titulo, texto: contenido.presentacion),
      NuestrasCabanas(catalogo: catalogo),
      const LlamadoFinal(),
    ]);
  }
}
