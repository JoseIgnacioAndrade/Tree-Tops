import '../../../core/domain/fecha.dart';
import '../../../core/domain/mes.dart';

const _meses = [
  'enero',
  'febrero',
  'marzo',
  'abril',
  'mayo',
  'junio',
  'julio',
  'agosto',
  'septiembre',
  'octubre',
  'noviembre',
  'diciembre',
];

String _dos(int n) => n.toString().padLeft(2, '0');

/// "enero 2027"
String textoMes(Mes mes) => '${_meses[mes.mes - 1]} ${mes.anio}';

/// "05/01/2027"
String textoFechaCorta(Fecha fecha) => '${_dos(fecha.dia)}/${_dos(fecha.mes)}/${fecha.anio}';

/// "20 de enero de 2027" (para lectores de pantalla)
String textoFechaLarga(Fecha fecha) => '${fecha.dia} de ${_meses[fecha.mes - 1]} de ${fecha.anio}';

/// "10 ocupada, enero de 2027": empieza con lo que se ve en el botón,
/// "10 Ocupada" (WCAG 2.5.3, spec 009 criterio 4).
String textoDiaOcupado(Fecha fecha) => '${fecha.dia} ocupada, ${_meses[fecha.mes - 1]} de ${fecha.anio}';

/// "1 noche", "5 noches"
String textoNoches(int noches) => noches == 1 ? '1 noche' : '$noches noches';
