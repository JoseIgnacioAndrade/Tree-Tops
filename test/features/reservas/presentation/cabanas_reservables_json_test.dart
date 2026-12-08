import 'package:test/test.dart';
import 'package:tree_tops_web/core/domain/imagen.dart';
import 'package:tree_tops_web/core/domain/seo.dart';
import 'package:tree_tops_web/features/cabanas/domain/entities/cabana.dart';
import 'package:tree_tops_web/features/cabanas/domain/entities/catalogo_cabanas.dart';
import 'package:tree_tops_web/features/cabanas/domain/entities/precio_estadia.dart';
import 'package:tree_tops_web/features/reservas/domain/entities/cabana_reservable.dart';
import 'package:tree_tops_web/features/reservas/presentation/cabanas_reservables_json.dart';

Cabana cabana(String id, String nombre, int? capacidad) => Cabana(
  id: id,
  nombre: nombre,
  descripcion: 'Descripción ficticia',
  capacidad: capacidad,
  comodidades: const ['Ficticia'],
  precio: PrecioEstadia(dolares: 405, noches: 5),
  estadiaMinimaNoches: 5,
  fotos: [Imagen(ruta: '/images/x.svg', alt: 'Foto ficticia')],
  metaDescripcion: 'Meta ficticia',
);

void main() {
  test('resume el catálogo y vuelve a leerlo igual (ida y vuelta)', () {
    final catalogo = CatalogoCabanas(
      cabanas: [cabana('casa-del-arbol', 'Casa del Árbol', 4), cabana('sin-capacidad', 'Sin Capacidad', null)],
      seo: const Seo(titulo: 'Cabañas', descripcion: 'Ficticia'),
    );

    final texto = cabanasReservablesAJson(catalogo);
    final leidas = cabanasReservablesDesdeJson(texto);

    expect(leidas, [
      CabanaReservable(
        id: 'casa-del-arbol',
        nombre: 'Casa del Árbol',
        capacidad: 4,
        precio: PrecioEstadia(dolares: 405, noches: 5),
        estadiaMinimaNoches: 5,
      ),
      CabanaReservable(
        id: 'sin-capacidad',
        nombre: 'Sin Capacidad',
        capacidad: null,
        precio: PrecioEstadia(dolares: 405, noches: 5),
        estadiaMinimaNoches: 5,
      ),
    ]);
    expect(texto, isNot(contains('Descripción ficticia')), reason: 'solo viaja lo necesario');
  });

  test('un texto inválido da una lista vacía (el formulario pedirá elegir cabaña)', () {
    expect(cabanasReservablesDesdeJson('no es json'), isEmpty);
    expect(cabanasReservablesDesdeJson('[{"id": 1}]'), isEmpty);
  });
}
