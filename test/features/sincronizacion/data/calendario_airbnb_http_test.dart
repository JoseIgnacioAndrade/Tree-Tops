import 'dart:async';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:test/test.dart';
import 'package:tree_tops_web/core/domain/fallos.dart';
import 'package:tree_tops_web/core/domain/fecha.dart';
import 'package:tree_tops_web/core/domain/result.dart';
import 'package:tree_tops_web/features/sincronizacion/data/calendario_airbnb_http.dart';

const _ical =
    'BEGIN:VCALENDAR\r\nVERSION:2.0\r\nBEGIN:VEVENT\r\nDTEND;VALUE=DATE:20270122\r\n'
    'DTSTART;VALUE=DATE:20270120\r\nSUMMARY:Reserved\r\nEND:VEVENT\r\nEND:VCALENDAR\r\n';

final _enlace = Uri.parse('https://calendario.ejemplo.test/ical/123.ics?t=secreto-ficticio');

CalendarioAirbnbHttp repositorio(MockClient servidor) => CalendarioAirbnbHttp(
  servidor,
  enlaces: {'cabana-ilalo': _enlace},
  timeout: const Duration(milliseconds: 200),
);

/// Ningún detalle de error puede contener el enlace secreto.
void sinEnlace(Result<Set<Fecha>> resultado) {
  final detalle = switch ((resultado as Fallo).error) {
    ErrorInesperado(:final detalle) => detalle,
    _ => '',
  };
  expect(detalle, isNot(contains('secreto')));
  expect(detalle, isNot(contains('calendario.ejemplo.test')));
}

void main() {
  test('pide el enlace de la cabaña y devuelve sus noches', () async {
    Uri? pedido;
    final servidor = MockClient((request) async {
      pedido = request.url;
      return http.Response(_ical, 200, headers: {'content-type': 'text/calendar; charset=utf-8'});
    });

    final resultado = await repositorio(servidor).nochesBloqueadas('cabana-ilalo');

    expect(pedido, _enlace);
    expect((resultado as Exito).valor, {Fecha.parse('2027-01-20'), Fecha.parse('2027-01-21')});
  });

  test('una cabaña sin enlace es ErrorInesperado', () async {
    final resultado = await repositorio(MockClient((_) async => http.Response(_ical, 200))).nochesBloqueadas('otra');
    expect((resultado as Fallo).error, isA<ErrorInesperado>());
  });

  test('una respuesta distinta de 200 es ErrorInesperado, sin el enlace en el detalle', () async {
    final resultado = await repositorio(
      MockClient((_) async => http.Response('', 503)),
    ).nochesBloqueadas('cabana-ilalo');
    expect((resultado as Fallo).error, isA<ErrorInesperado>());
    sinEnlace(resultado);
  });

  test('un contenido que no es iCal es ErrorInesperado, sin el enlace en el detalle', () async {
    final resultado = await repositorio(
      MockClient((_) async => http.Response('<html></html>', 200)),
    ).nochesBloqueadas('cabana-ilalo');
    expect((resultado as Fallo).error, isA<ErrorInesperado>());
    sinEnlace(resultado);
  });

  test('sin red o sin respuesta a tiempo es SinConexion', () async {
    final sinRed = MockClient((request) async => throw http.ClientException('sin red', request.url));
    expect(((await repositorio(sinRed).nochesBloqueadas('cabana-ilalo')) as Fallo).error, isA<SinConexion>());

    final lento = MockClient((_) => Completer<http.Response>().future);
    expect(((await repositorio(lento).nochesBloqueadas('cabana-ilalo')) as Fallo).error, isA<SinConexion>());
  });
}
