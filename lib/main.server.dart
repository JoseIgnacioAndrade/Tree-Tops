/// The entrypoint for the **server** environment.
///
/// The [main] method will only be executed on the server during pre-rendering.
/// To run code on the client, check the `main.client.dart` file.
library;

// Server-specific Jaspr import.
import 'package:jaspr/server.dart';

// Imports the [App] component.
import 'app/app.dart';
import 'app/di.dart';
import 'features/cabanas/domain/usecases/obtener_catalogo_cabanas.dart';

// This file is generated automatically by Jaspr, do not remove or edit.
import 'main.server.options.dart';

Future<void> main() async {
  // Initializes the server environment with the generated default options.
  Jaspr.initializeApp(
    options: defaultServerOptions,
  );

  // Registra las dependencias (composition root) antes de construir la app.
  configurarDependencias();

  // Las rutas de las cabañas se generan a partir del catálogo (plan 002).
  final catalogo = await sl<ObtenerCatalogoCabanas>()();

  // Starts the app.
  //
  // [Document] renders the root document structure (<html>, <head> and <body>)
  // with the provided parameters and components.
  runApp(
    Document(
      title: 'Tree Tops',
      lang: 'es',
      // Los estilos globales viven en lib/core/theme.dart (spec 006).
      body: App(catalogo: catalogo),
    ),
  );
}
