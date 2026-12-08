// Hook PreToolUse (Bash y PowerShell): bloquea acciones peligrosas.
// Salida 2 = Claude Code cancela el comando y le muestra el motivo al agente.
import { readFileSync } from 'node:fs';
import { motivoBloqueo } from './reglas.mjs';

const entrada = JSON.parse(readFileSync(0, 'utf8') || '{}');
const motivo = motivoBloqueo(entrada?.tool_input?.command);
if (motivo) {
  process.stderr.write(`Bloqueado por el hook proteger.mjs: ${motivo}\n`);
  process.exit(2);
}
