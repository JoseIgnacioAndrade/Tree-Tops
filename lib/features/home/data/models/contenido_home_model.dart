import 'dart:convert';

import '../../domain/entities/contenido_home.dart';
import '../../../../core/domain/imagen.dart';
import '../../../../core/domain/seo.dart';

/// Formato de `content/home.json` (ver plan 001).
class ContenidoHomeModel {
  const ContenidoHomeModel(this._json);

  factory ContenidoHomeModel.fromJsonString(String fuente) {
    final json = jsonDecode(fuente);
    if (json is! Map<String, dynamic>) {
      throw const FormatException('content/home.json debe ser un objeto JSON');
    }
    final modelo = ContenidoHomeModel(json);
    modelo.aEntidad(); // Valida todos los campos al crear el modelo.
    return modelo;
  }

  final Map<String, dynamic> _json;

  ContenidoHome aEntidad() {
    // Los campos se leen en el mismo orden que en el archivo, para que el
    // error nombre el primer campo que falta.
    final titulo = _texto(_json, 'titulo');
    final frase = _texto(_json, 'frase');
    final presentacion = _texto(_json, 'presentacion');
    final ubicacion = _texto(_json, 'ubicacion');
    final imagen = _objeto(_json, 'imagenPrincipal');
    final textoBotonReserva = _texto(_json, 'textoBotonReserva');
    final seo = _objeto(_json, 'seo');
    return ContenidoHome(
      titulo: titulo,
      frase: frase,
      presentacion: presentacion,
      ubicacion: ubicacion,
      imagenPrincipal: Imagen(ruta: _texto(imagen, 'ruta'), alt: _texto(imagen, 'alt')),
      textoBotonReserva: textoBotonReserva,
      seo: Seo(titulo: _texto(seo, 'titulo'), descripcion: _texto(seo, 'descripcion')),
    );
  }

  static String _texto(Map<String, dynamic> json, String campo) {
    final valor = json[campo];
    if (valor is! String || valor.trim().isEmpty) {
      throw FormatException('content/home.json: falta el texto "$campo"');
    }
    return valor;
  }

  static Map<String, dynamic> _objeto(Map<String, dynamic> json, String campo) {
    final valor = json[campo];
    if (valor is! Map<String, dynamic>) {
      throw FormatException('content/home.json: falta el objeto "$campo"');
    }
    return valor;
  }
}
