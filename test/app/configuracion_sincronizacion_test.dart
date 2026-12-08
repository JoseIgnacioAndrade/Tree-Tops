import 'package:test/test.dart';
import 'package:tree_tops_web/app/configuracion_sincronizacion.dart';
import 'package:tree_tops_web/core/domain/fecha.dart';

const _cabanas = ['casa-del-arbol', 'cabana-ilalo', 'casa-de-piedra'];

ConfiguracionSincronizacion config(
  List<String> argumentos,
  Map<String, String> entorno, {
  Map<String, String> archivos = const {},
}) => ConfiguracionSincronizacion.desde(
  argumentos: argumentos,
  entorno: entorno,
  cabanas: _cabanas,
  leerArchivo: (ruta) => archivos[ruta] ?? (throw FormatException('No existe $ruta')),
);

void main() {
  test('el nombre de la variable sale del id de la cabaña', () {
    expect(variableDeCabana('cabana-ilalo'), 'AIRBNB_ICAL_CABANA_ILALO');
    expect(variableDeCabana('casa-del-arbol'), 'AIRBNB_ICAL_CASA_DEL_ARBOL');
  });

  test('producción: Firestore real con la cuenta de servicio y los enlaces configurados', () {
    final c = config([], {
      'FIREBASE_PROJECT_ID': 'proyecto-ficticio',
      'FIREBASE_SERVICE_ACCOUNT': '{"type":"service_account"}',
      'AIRBNB_ICAL_CABANA_ILALO': 'https://calendario.ejemplo.test/1.ics?t=x',
      'AIRBNB_ICAL_CASA_DE_PIEDRA': '',
    });

    expect(c.urlFirestore, 'https://firestore.googleapis.com/v1');
    expect(c.proyecto, 'proyecto-ficticio');
    expect(c.cuentaDeServicio, '{"type":"service_account"}');
    expect(c.tokenEmulador, isNull);
    expect(c.enlaces, {'cabana-ilalo': Uri.parse('https://calendario.ejemplo.test/1.ics?t=x')});
    expect(c.hoy, isNull);
  });

  test('emulador por argumentos: Bearer owner y sin cuenta de servicio', () {
    final c = config(['--emulador', '127.0.0.1:8085', '--proyecto', 'demo-treetops', '--hoy', '2027-01-05'], {});

    expect(c.urlFirestore, 'http://127.0.0.1:8085/v1');
    expect(c.proyecto, 'demo-treetops');
    expect(c.tokenEmulador, 'owner');
    expect(c.hoy, Fecha.parse('2027-01-05'));
  });

  test('emulador por FIRESTORE_EMULATOR_HOST', () {
    final c = config([], {'FIRESTORE_EMULATOR_HOST': '127.0.0.1:8085', 'FIREBASE_PROJECT_ID': 'demo-treetops'});
    expect(c.urlFirestore, 'http://127.0.0.1:8085/v1');
    expect(c.tokenEmulador, 'owner');
  });

  test('--env-file agrega variables; las del entorno tienen prioridad', () {
    final c = config(
      ['--env-file', '.env', '--emulador', '127.0.0.1:8085', '--proyecto', 'demo-treetops'],
      {'AIRBNB_ICAL_CASA_DEL_ARBOL': 'https://calendario.ejemplo.test/entorno.ics'},
      archivos: {
        '.env':
            '# comentario\r\n\r\nAIRBNB_ICAL_CASA_DEL_ARBOL=https://calendario.ejemplo.test/archivo.ics\r\n'
            'AIRBNB_ICAL_CABANA_ILALO="https://calendario.ejemplo.test/ilalo.ics?t=a=b"\r\n',
      },
    );

    expect(c.enlaces, {
      'casa-del-arbol': Uri.parse('https://calendario.ejemplo.test/entorno.ics'),
      'cabana-ilalo': Uri.parse('https://calendario.ejemplo.test/ilalo.ics?t=a=b'),
    });
  });

  test('errores de configuración: el mensaje nombra la variable, nunca el enlace', () {
    expect(() => config([], {'FIREBASE_SERVICE_ACCOUNT': '{}'}), throwsA(isA<FormatException>()));
    expect(() => config([], {'FIREBASE_PROJECT_ID': 'p'}), throwsA(isA<FormatException>()));
    expect(() => config(['--hoy', 'mañana', '--emulador', 'h:1', '--proyecto', 'p'], {}), throwsFormatException);
    expect(() => config(['--desconocido'], {}), throwsFormatException);

    try {
      config(['--emulador', 'h:1', '--proyecto', 'p'], {'AIRBNB_ICAL_CABANA_ILALO': 'ftp://secreto-ficticio'});
      fail('debía fallar');
    } on FormatException catch (error) {
      expect(error.message, contains('AIRBNB_ICAL_CABANA_ILALO'));
      expect(error.toString(), isNot(contains('secreto-ficticio')));
    }
  });
}
