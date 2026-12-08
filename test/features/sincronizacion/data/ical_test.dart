import 'package:test/test.dart';
import 'package:tree_tops_web/core/domain/fecha.dart';
import 'package:tree_tops_web/features/sincronizacion/data/ical.dart';

/// Calendario con el formato de Airbnb (CRLF, líneas dobladas) y datos ficticios.
String calendario(List<String> eventos, {String salto = '\r\n'}) => [
  'BEGIN:VCALENDAR',
  'PRODID:-//Airbnb Inc//Hosting Calendar 1.0//EN',
  'CALSCALE:GREGORIAN',
  'VERSION:2.0',
  ...eventos,
  'END:VCALENDAR',
  '',
].join(salto);

String evento(String inicio, String? fin, {String resumen = 'Reserved', List<String> extra = const []}) => [
  'BEGIN:VEVENT',
  if (fin != null) 'DTEND;VALUE=DATE:$fin',
  'DTSTART;VALUE=DATE:$inicio',
  'UID:ficticio@airbnb.com',
  ...extra,
  'SUMMARY:$resumen',
  'END:VEVENT',
].join('\r\n');

Set<Fecha> fechas(List<String> isos) => {for (final iso in isos) Fecha.parse(iso)};

void main() {
  test('una reserva ocupa desde la llegada hasta la noche anterior a la salida', () {
    final texto = calendario([evento('20270120', '20270123')]);
    expect(nochesDeIcal(texto), fechas(['2027-01-20', '2027-01-21', '2027-01-22']));
  });

  test('reservas y bloqueos ("Not available") ocupan igual', () {
    final texto = calendario([
      evento('20270120', '20270122'),
      evento('20270201', '20270202', resumen: 'Airbnb (Not available)'),
    ]);
    expect(nochesDeIcal(texto), fechas(['2027-01-20', '2027-01-21', '2027-02-01']));
  });

  test('una estadía que cruza de mes y de año', () {
    final texto = calendario([evento('20261230', '20270102')]);
    expect(nochesDeIcal(texto), fechas(['2026-12-30', '2026-12-31', '2027-01-01']));
  });

  test('ignora la descripción con datos del huésped, aunque venga en líneas dobladas', () {
    final texto = calendario([
      evento(
        '20270120',
        '20270121',
        extra: [
          'DESCRIPTION:Reservation URL: https://www.airbnb.com/hosting/reservations/de',
          ' tails/FICTICIO\\nPhone Number (Last 4 Digits): 0000',
        ],
      ),
    ]);
    expect(nochesDeIcal(texto), fechas(['2027-01-20']));
  });

  test('acepta saltos de línea LF y una fecha con hora (toma solo el día)', () {
    final texto = calendario([
      'BEGIN:VEVENT\nDTSTART:20270120T150000Z\nDTEND:20270122T110000Z\nEND:VEVENT',
    ], salto: '\n');
    expect(nochesDeIcal(texto), fechas(['2027-01-20', '2027-01-21']));
  });

  test('sin DTEND ocupa una sola noche', () {
    expect(nochesDeIcal(calendario([evento('20270120', null)])), fechas(['2027-01-20']));
  });

  test('un evento con la salida igual o anterior a la llegada no ocupa noches', () {
    expect(nochesDeIcal(calendario([evento('20270120', '20270120')])), isEmpty);
  });

  test('un calendario sin eventos no ocupa noches', () {
    expect(nochesDeIcal(calendario([])), isEmpty);
  });

  test('un texto que no es iCal es FormatException', () {
    expect(() => nochesDeIcal('<html>Inicia sesión</html>'), throwsFormatException);
  });

  test('una fecha mal escrita es FormatException', () {
    expect(() => nochesDeIcal(calendario([evento('2027-01-20', '20270122')])), throwsFormatException);
  });
}
