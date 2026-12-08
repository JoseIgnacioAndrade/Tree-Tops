import 'package:mocktail/mocktail.dart';
import 'package:test/test.dart';
import 'package:tree_tops_web/features/home/domain/entities/contenido_home.dart';
import 'package:tree_tops_web/features/home/domain/entities/imagen.dart';
import 'package:tree_tops_web/features/home/domain/entities/seo.dart';
import 'package:tree_tops_web/features/home/domain/repositories/home_repository.dart';
import 'package:tree_tops_web/features/home/domain/usecases/obtener_contenido_home.dart';

class _HomeRepositoryMock extends Mock implements HomeRepository {}

void main() {
  final contenido = ContenidoHome(
    titulo: 'Tree Tops',
    frase: 'Frase de prueba',
    presentacion: 'Presentación de prueba',
    ubicacion: 'Ubicación de prueba',
    imagenPrincipal: Imagen(ruta: '/images/a.webp', alt: 'Imagen de prueba'),
    textoBotonReserva: 'Reservar',
    seo: const Seo(titulo: 'Título de prueba', descripcion: 'Descripción de prueba'),
  );

  test('devuelve el contenido que entrega el repositorio', () async {
    final repositorio = _HomeRepositoryMock();
    when(repositorio.obtenerContenido).thenAnswer((_) async => contenido);

    final resultado = await ObtenerContenidoHome(repositorio)();

    expect(resultado, contenido);
    verify(repositorio.obtenerContenido).called(1);
  });
}
