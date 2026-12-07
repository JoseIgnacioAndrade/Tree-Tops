import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

import '../../domain/entities/cabana.dart';
import '../components/cabana_detalle.dart';

/// Página `/cabanas/<id>`: una por cabaña, generada en el build.
class CabanaDetallePage extends StatelessComponent {
  const CabanaDetallePage({required this.cabana, required this.mesesHaciaAdelante, super.key});

  final Cabana cabana;
  final int mesesHaciaAdelante;

  @override
  Component build(BuildContext context) {
    return main_(classes: 'pagina', [
      Document.head(title: '${cabana.nombre} – Tree Tops Lodge', meta: {'description': cabana.metaDescripcion}),
      h1([.text(cabana.nombre)]),
      CabanaDetalle(cabana: cabana, mesesHaciaAdelante: mesesHaciaAdelante),
    ]);
  }
}
