import { test } from 'node:test';
import assert from 'node:assert/strict';
import { archivoDart, motivoBloqueo } from './reglas.mjs';

test('bloquea push directo a main y force push', () => {
  assert.ok(motivoBloqueo('git push origin main'));
  assert.ok(motivoBloqueo('git push origin HEAD:main'));
  assert.ok(motivoBloqueo('git push --force origin feature/x'));
  assert.ok(motivoBloqueo('git push -f'));
});

test('permite push a una rama de feature', () => {
  assert.equal(motivoBloqueo('git push -u origin feature/010-cierre'), null);
  assert.equal(motivoBloqueo('git push origin docs/maintenance'), null);
});

test('bloquea borrados recursivos', () => {
  assert.ok(motivoBloqueo('rm -rf build'));
  assert.ok(motivoBloqueo('rm -fr lib'));
  assert.ok(motivoBloqueo('Remove-Item -Recurse -Force build'));
  assert.equal(motivoBloqueo('rm -f scripts/_medir.mjs'), null);
});

test('bloquea leer o copiar .env, pero no .env.example', () => {
  assert.ok(motivoBloqueo('cat .env'));
  assert.ok(motivoBloqueo('Get-Content ".env"'));
  assert.equal(motivoBloqueo('cat .env.example'), null);
});

test('comandos comunes pasan', () => {
  for (const c of ['dart test', 'npm run bdd', 'git status', 'jaspr build', undefined]) {
    assert.equal(motivoBloqueo(c), null);
  }
});

test('solo los archivos .dart pasan por el hook de calidad', () => {
  assert.equal(archivoDart({ tool_input: { file_path: 'lib/a.dart' } }), 'lib/a.dart');
  assert.equal(archivoDart({ tool_input: { file_path: 'docs/a.md' } }), null);
  assert.equal(archivoDart({}), null);
});
