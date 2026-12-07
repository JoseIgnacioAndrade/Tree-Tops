/// Una fecha de calendario (año, mes y día) **sin hora ni zona horaria**.
///
/// Una noche de estadía es una fecha, no un instante: usar `DateTime` con hora
/// provoca errores de zona horaria (Ecuador es UTC−5). Se escribe `AAAA-MM-DD`.
class Fecha implements Comparable<Fecha> {
  Fecha(this.anio, this.mes, this.dia) {
    final real = DateTime.utc(anio, mes, dia);
    if (mes < 1 || mes > 12 || real.year != anio || real.month != mes || real.day != dia) {
      throw ArgumentError('Fecha inválida: $anio-$mes-$dia');
    }
  }

  /// Toma solo la fecha local de [momento] (ignora la hora).
  factory Fecha.desde(DateTime momento) => Fecha(momento.year, momento.month, momento.day);

  /// Lee `AAAA-MM-DD`.
  factory Fecha.parse(String texto) {
    final partes = _formato.firstMatch(texto);
    if (partes == null) throw FormatException('Se esperaba AAAA-MM-DD', texto);
    try {
      return Fecha(int.parse(partes[1]!), int.parse(partes[2]!), int.parse(partes[3]!));
    } on ArgumentError {
      throw FormatException('Fecha inexistente', texto);
    }
  }

  static final _formato = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$');

  final int anio;
  final int mes;
  final int dia;

  DateTime get _utc => DateTime.utc(anio, mes, dia);

  Fecha siguiente() => _desdeUtc(_utc.add(const Duration(days: 1)));

  /// Días desde esta fecha hasta [otra] (negativo si [otra] es anterior).
  int diasHasta(Fecha otra) => otra._utc.difference(_utc).inDays;

  /// Lunes = 1 … domingo = 7.
  int get diaSemana => _utc.weekday;

  static Fecha _desdeUtc(DateTime utc) => Fecha(utc.year, utc.month, utc.day);

  @override
  int compareTo(Fecha otra) => _utc.compareTo(otra._utc);

  bool operator <(Fecha otra) => compareTo(otra) < 0;
  bool operator <=(Fecha otra) => compareTo(otra) <= 0;
  bool operator >(Fecha otra) => compareTo(otra) > 0;
  bool operator >=(Fecha otra) => compareTo(otra) >= 0;

  @override
  bool operator ==(Object other) => other is Fecha && other.anio == anio && other.mes == mes && other.dia == dia;

  @override
  int get hashCode => Object.hash(anio, mes, dia);

  @override
  String toString() =>
      '${anio.toString().padLeft(4, '0')}-${mes.toString().padLeft(2, '0')}-${dia.toString().padLeft(2, '0')}';
}
