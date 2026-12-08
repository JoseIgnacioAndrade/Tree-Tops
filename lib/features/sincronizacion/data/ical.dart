import '../../../core/domain/fecha.dart';

/// Noches ocupadas de un calendario iCal (RFC 5545) como el que exporta Airbnb.
///
/// Cada `VEVENT` ocupa desde `DTSTART` hasta la noche anterior a `DTEND` (el
/// día de salida queda libre); sin `DTEND`, una sola noche. Solo se leen esas
/// dos fechas: `SUMMARY`, `DESCRIPTION` (con datos del huésped) y el resto se
/// descartan. Lanza [FormatException] si el texto no es iCal o una fecha es inválida.
Set<Fecha> nochesDeIcal(String texto) {
  // Las líneas largas se "doblan": la continuación empieza con espacio o tab.
  final lineas = texto.replaceAll(RegExp(r'\r?\n[ \t]'), '').split(RegExp(r'\r?\n'));
  if (lineas.isEmpty || lineas.first.trim() != 'BEGIN:VCALENDAR') {
    throw const FormatException('No es un calendario iCal');
  }

  final noches = <Fecha>{};
  Fecha? inicio;
  Fecha? fin;
  var enEvento = false;
  for (final linea in lineas) {
    if (linea == 'BEGIN:VEVENT') {
      enEvento = true;
      inicio = null;
      fin = null;
    } else if (linea == 'END:VEVENT') {
      enEvento = false;
      if (inicio == null) continue;
      final salida = fin ?? inicio.siguiente();
      for (var noche = inicio; noche < salida; noche = noche.siguiente()) {
        noches.add(noche);
      }
    } else if (enEvento && linea.startsWith('DTSTART')) {
      inicio = _fecha(linea);
    } else if (enEvento && linea.startsWith('DTEND')) {
      fin = _fecha(linea);
    }
  }
  return noches;
}

final _formato = RegExp(r'^(\d{4})(\d{2})(\d{2})(?:T\d{6}Z?)?$');

/// `DTSTART;VALUE=DATE:20270120` o `DTSTART:20270120T150000Z` → 2027-01-20.
Fecha _fecha(String linea) {
  final valor = linea.substring(linea.lastIndexOf(':') + 1);
  final partes = _formato.firstMatch(valor);
  if (partes == null) throw const FormatException('Fecha iCal inválida');
  try {
    return Fecha(int.parse(partes[1]!), int.parse(partes[2]!), int.parse(partes[3]!));
  } on ArgumentError {
    throw const FormatException('Fecha iCal inexistente');
  }
}
