// Hook PostToolUse (Edit y Write): después de editar un archivo .dart lo
// formatea y lo analiza. Si el analizador encuentra errores o advertencias,
// sale con 2 y el agente los ve de inmediato (en vez de enterarse en el CI).
import { readFileSync } from 'node:fs';
import { spawnSync } from 'node:child_process';
import { archivoDart } from './reglas.mjs';

const ruta = archivoDart(JSON.parse(readFileSync(0, 'utf8') || '{}'));
if (!ruta) process.exit(0);
if (ruta.includes('"')) {
  process.stderr.write(`Ruta con comillas, no se analiza: ${ruta}\n`);
  process.exit(2);
}

// Con shell: en Windows `dart` es `dart.bat` (Flutter) y Node no lo ejecuta
// sin shell. La ruta va entre comillas porque tiene espacios ("Jose Ignacio").
const correr = (accion) => spawnSync(`dart ${accion} "${ruta}"`, { encoding: 'utf8', shell: true });

correr('format');
const analisis = correr('analyze');
if (analisis.error) {
  process.stderr.write(`No se pudo ejecutar dart: ${analisis.error.message}\n`);
  process.exit(2);
}
if (analisis.status !== 0) {
  process.stderr.write(`dart analyze encontró problemas en ${ruta}:\n${analisis.stdout}${analisis.stderr}`);
  process.exit(2);
}
