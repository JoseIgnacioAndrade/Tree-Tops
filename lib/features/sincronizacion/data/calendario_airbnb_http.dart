import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../../core/domain/fallos.dart';
import '../../../core/domain/fecha.dart';
import '../../../core/domain/result.dart';
import '../domain/repositories/calendario_externo_repository.dart';
import 'ical.dart';

/// Descarga el calendario iCal de Airbnb de cada cabaña (spec 007).
///
/// Los [enlaces] son secretos: dan acceso a las fechas y a datos parciales de
/// los huéspedes. Por eso ningún [Fallo] los incluye; solo nombra la cabaña.
class CalendarioAirbnbHttp implements CalendarioExternoRepository {
  const CalendarioAirbnbHttp(this._http, {required this.enlaces, this.timeout = const Duration(seconds: 30)});

  final http.Client _http;

  /// Id de la cabaña → enlace iCal secreto.
  final Map<String, Uri> enlaces;
  final Duration timeout;

  @override
  Future<Result<Set<Fecha>>> nochesBloqueadas(String cabanaId) async {
    final enlace = enlaces[cabanaId];
    if (enlace == null) return Fallo(ErrorInesperado('$cabanaId no tiene calendario de Airbnb'));

    final http.Response respuesta;
    try {
      respuesta = await _http.get(enlace, headers: {'accept': 'text/calendar'}).timeout(timeout);
    } on TimeoutException {
      return const Fallo(SinConexion());
    } on http.ClientException {
      return const Fallo(SinConexion());
    }

    if (respuesta.statusCode != 200) {
      return Fallo(ErrorInesperado('Airbnb respondió ${respuesta.statusCode} para $cabanaId'));
    }
    try {
      return Exito(nochesDeIcal(utf8.decode(respuesta.bodyBytes, allowMalformed: true)));
    } on FormatException catch (error) {
      return Fallo(ErrorInesperado('El calendario de Airbnb de $cabanaId no es válido: ${error.message}'));
    }
  }
}
