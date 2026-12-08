// Reglas de los hooks de Claude Code (bloque avanzado "Hooks de calidad o
// seguridad"). Funciones puras: se prueban con `node --test scripts/hooks`.

/** Motivo para bloquear un comando de terminal, o null si se permite. */
export function motivoBloqueo(comando) {
  const c = ` ${String(comando ?? '').replace(/\s+/g, ' ')} `;
  const reglas = [
    [/\bgit push\b[^|;&]*\s(--force|-f|--force-with-lease)\b/, 'No se hace force push (AGENTS.md: historial trazable).'],
    [/\bgit push\b[^|;&]*\s(origin\s+)?(HEAD:)?(refs\/heads\/)?main\b/, 'No se hace push directo a main: solo por pull request con el CI en verde (AGENTS.md).'],
    [/\brm\s+(-[a-zA-Z]*r[a-zA-Z]*f|-[a-zA-Z]*f[a-zA-Z]*r)\b/, 'No se borran carpetas con rm -rf sin confirmación del autor (AGENTS.md).'],
    [/\bRemove-Item\b[^|;]*-Recurse\b/i, 'No se borran carpetas con Remove-Item -Recurse sin confirmación del autor (AGENTS.md).'],
    [/(^|[\s"'/\\])\.env(\s|["']|$)/, 'El archivo .env tiene secretos (URLs iCal de Airbnb): el agente no lo lee ni lo copia.'],
  ];
  for (const [patron, motivo] of reglas) if (patron.test(c)) return motivo;
  return null;
}

/** Ruta del archivo editado si es Dart, o null. */
export function archivoDart(entrada) {
  const ruta = entrada?.tool_input?.file_path ?? entrada?.tool_response?.filePath;
  return typeof ruta === 'string' && ruta.endsWith('.dart') ? ruta : null;
}
