import 'dart:io';

import 'package:test/test.dart';
import 'package:tree_tops_web/features/home/data/datasources/home_local_data_source.dart';
import 'package:tree_tops_web/features/home/data/models/contenido_home_model.dart';
import 'package:tree_tops_web/features/home/data/repositories/home_repository_impl.dart';
import 'package:tree_tops_web/features/home/domain/entities/contenido_home.dart';
import 'package:tree_tops_web/features/home/domain/entities/imagen.dart';
import 'package:tree_tops_web/features/home/domain/entities/seo.dart';

void main() {
  final esperado = ContenidoHome(
    titulo: 'Tree Tops',
    frase: 'Frase ficticia de prueba',
    presentacion: 'Presentación ficticia',
    ubicacion: 'Lugar ficticio',
    imagenPrincipal: Imagen(ruta: '/images/prueba.webp', alt: 'Imagen ficticia de prueba'),
    textoBotonReserva: 'Reservar',
    seo: const Seo(titulo: 'Tree Tops Lodge – Prueba', descripcion: 'Descripción ficticia'),
  );

  group('ContenidoHomeModel', () {
    test('fromJson convierte el JSON de content/ en la entidad', () {
      final json = File('test/fixtures/home.json').readAsStringSync();

      expect(ContenidoHomeModel.fromJsonString(json).aEntidad(), esperado);
    });

    test('falla con un mensaje claro si falta un campo obligatorio', () {
      expect(
        () => ContenidoHomeModel.fromJsonString('{"titulo": "Tree Tops"}'),
        throwsA(isA<FormatException>().having((e) => e.message, 'message', contains('frase'))),
      );
    });
  });

  group('HomeRepositoryImpl', () {
    test('lee el archivo indicado y devuelve la entidad', () async {
      final repositorio = HomeRepositoryImpl(HomeLocalDataSource('test/fixtures/home.json'));

      expect(await repositorio.obtenerContenido(), esperado);
    });

    test('el contenido real de content/home.json es válido', () async {
      final repositorio = HomeRepositoryImpl(HomeLocalDataSource('content/home.json'));

      final contenido = await repositorio.obtenerContenido();

      expect(contenido.titulo, 'Tree Tops');
      expect(contenido.textoBotonReserva, 'Reservar');
    });
  });
}
