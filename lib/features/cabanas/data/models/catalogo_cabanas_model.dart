import 'dart:convert';

import '../../../../core/domain/imagen.dart';
import '../../../../core/domain/seo.dart';
import '../../domain/entities/cabana.dart';
import '../../domain/entities/catalogo_cabanas.dart';
import '../../domain/entities/precio_estadia.dart';

/// Formato de `content/cabanas.json` (ver plan 002).
///
/// Los errores indican la ruta del campo (por ejemplo `cabanas[1].precio.dolares`)
/// para que quien edite el contenido sepa exactamente qué corregir.
class CatalogoCabanasModel {
  const CatalogoCabanasModel._(this._entidad);

  factory CatalogoCabanasModel.fromJsonString(String fuente) {
    final raiz = _Lector(jsonDecode(fuente), '');
    final seo = raiz.objeto('seo');
    final cabanas = raiz.lista('cabanas');
    return CatalogoCabanasModel._(
      CatalogoCabanas(
        seo: Seo(titulo: seo.texto('titulo'), descripcion: seo.texto('descripcion')),
        mesesHaciaAdelante: raiz.entero('mesesHaciaAdelante'),
        cabanas: [for (var i = 0; i < cabanas.length; i++) _cabana(cabanas.elemento(i))],
      ),
    );
  }

  final CatalogoCabanas _entidad;

  CatalogoCabanas aEntidad() => _entidad;

  static Cabana _cabana(_Lector json) {
    final id = json.texto('id');
    final nombre = json.texto('nombre');
    final descripcion = json.texto('descripcion');
    final capacidad = json.enteroOpcional('capacidad');
    final comodidades = json.lista('comodidades');
    final precio = json.objeto('precio');
    final estadiaMinima = json.entero('estadiaMinimaNoches');
    final fotos = json.lista('fotos');
    return Cabana(
      id: id,
      nombre: nombre,
      descripcion: descripcion,
      capacidad: capacidad,
      comodidades: [for (var i = 0; i < comodidades.length; i++) comodidades.textoEn(i)],
      precio: PrecioEstadia(dolares: precio.entero('dolares'), noches: precio.entero('noches')),
      estadiaMinimaNoches: estadiaMinima,
      fotos: [
        for (var i = 0; i < fotos.length; i++)
          Imagen(ruta: fotos.elemento(i).texto('ruta'), alt: fotos.elemento(i).texto('alt')),
      ],
      metaDescripcion: json.texto('metaDescripcion'),
      airbnb: switch (json.textoOpcional('airbnb')) {
        null => null,
        final enlace => Uri.parse(enlace),
      },
      ubicacion: json.textoOpcional('ubicacion'),
    );
  }
}

/// Lee valores de un JSON recordando la ruta, para dar errores precisos.
class _Lector {
  _Lector(this._valor, this._ruta);

  final Object? _valor;
  final String _ruta;

  String _hijo(String campo) => _ruta.isEmpty ? campo : '$_ruta.$campo';

  Object? _campo(String campo) {
    final valor = _valor;
    if (valor is! Map<String, dynamic>) throw _error(_ruta.isEmpty ? '(raíz)' : _ruta, 'un objeto');
    return valor[campo];
  }

  String texto(String campo) {
    final valor = _campo(campo);
    if (valor is! String || valor.trim().isEmpty) throw _error(_hijo(campo), 'un texto no vacío');
    return valor;
  }

  String? textoOpcional(String campo) {
    final valor = _campo(campo);
    if (valor != null && (valor is! String || valor.trim().isEmpty)) {
      throw _error(_hijo(campo), 'un texto no vacío o no estar');
    }
    return valor as String?;
  }

  int entero(String campo) {
    final valor = _campo(campo);
    if (valor is! int) throw _error(_hijo(campo), 'un número entero');
    return valor;
  }

  int? enteroOpcional(String campo) {
    final valor = _campo(campo);
    if (valor != null && valor is! int) throw _error(_hijo(campo), 'un número entero o null');
    return valor as int?;
  }

  _Lector objeto(String campo) {
    final valor = _campo(campo);
    if (valor is! Map<String, dynamic>) throw _error(_hijo(campo), 'un objeto');
    return _Lector(valor, _hijo(campo));
  }

  _Lector lista(String campo) {
    final valor = _campo(campo);
    if (valor is! List) throw _error(_hijo(campo), 'una lista');
    return _Lector(valor, _hijo(campo));
  }

  int get length => (_valor as List).length;

  _Lector elemento(int i) => _Lector((_valor as List)[i], '$_ruta[$i]');

  String textoEn(int i) {
    final valor = (_valor as List)[i];
    if (valor is! String || valor.trim().isEmpty) throw _error('$_ruta[$i]', 'un texto no vacío');
    return valor;
  }

  static FormatException _error(String ruta, String esperado) =>
      FormatException('content/cabanas.json: "$ruta" debe ser $esperado');
}
