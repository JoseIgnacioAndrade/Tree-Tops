import { execFile } from 'node:child_process';
import { readdirSync, readFileSync, statSync } from 'node:fs';
import { createServer, type Server } from 'node:http';
import { join } from 'node:path';
import { expect } from '@playwright/test';
import { createBdd } from 'playwright-bdd';
import { noches, PROYECTO } from '../soporte/emulador';

// Steps de la spec 007. "Airbnb" es un servidor local con calendarios iCal
// ficticios; el sincronizador real (bin/sincronizar_airbnb.dart) se ejecuta
// contra Firebase Emulator. Ningún enlace real de Airbnb se usa en las pruebas.

const { Before, After, Given, When, Then } = createBdd();

const IDS: Record<string, string> = {
  'Casa del Árbol': 'casa-del-arbol',
  'Cabaña Ilaló': 'cabana-ilalo',
  'Casa de Piedra': 'casa-de-piedra',
};

type Evento = { llegada: string; salida: string; tipo: 'reserva' | 'bloqueo' };
let calendarios: Record<string, Evento[]> = {};
let caidos = new Set<string>();
let servidor: Server | undefined;
let urlServidor = '';
let ultima: { codigo: number; salida: string } | undefined;

Before({ tags: '@emulador' }, () => {
  calendarios = {};
  caidos = new Set();
  ultima = undefined;
});

After(async () => {
  await new Promise<void>((listo) => (servidor ? servidor.close(() => listo()) : listo()));
  servidor = undefined;
});

const sinGuiones = (iso: string) => iso.replaceAll('-', '');

/** iCal como lo publica Airbnb, con datos ficticios de huésped que NO deben guardarse. */
function ical(eventos: Evento[]): string {
  const lineas = ['BEGIN:VCALENDAR', 'PRODID:-//Airbnb Inc//Hosting Calendar 1.0//EN', 'CALSCALE:GREGORIAN', 'VERSION:2.0'];
  eventos.forEach((e, i) => {
    lineas.push('BEGIN:VEVENT', `DTEND;VALUE=DATE:${sinGuiones(e.salida)}`, `DTSTART;VALUE=DATE:${sinGuiones(e.llegada)}`);
    lineas.push(`UID:ficticio-${i}@airbnb.com`);
    if (e.tipo === 'reserva') {
      lineas.push('DESCRIPTION:Reservation URL: https://www.airbnb.com/hosting/reservations/de', ' tails/FICTICIO\\nPhone Number (Last 4 Digits): 0000');
      lineas.push('SUMMARY:Reserved');
    } else {
      lineas.push('SUMMARY:Airbnb (Not available)');
    }
    lineas.push('END:VEVENT');
  });
  lineas.push('END:VCALENDAR');
  return lineas.join('\r\n') + '\r\n';
}

async function iniciarServidor() {
  if (servidor) return;
  servidor = createServer((pedido, respuesta) => {
    const id = (pedido.url ?? '').replace(/^\/|\.ics.*$/g, '');
    if (caidos.has(id)) {
      respuesta.writeHead(503).end();
      return;
    }
    respuesta.writeHead(200, { 'content-type': 'text/calendar; charset=utf-8' }).end(ical(calendarios[id] ?? []));
  });
  await new Promise<void>((listo) => servidor!.listen(0, '127.0.0.1', () => listo()));
  const direccion = servidor.address() as { port: number };
  urlServidor = `http://127.0.0.1:${direccion.port}`;
}

function agregar(nombre: string, evento: Evento) {
  const id = IDS[nombre];
  (calendarios[id] ??= []).push(evento);
}

async function sincronizar() {
  await iniciarServidor();
  const entorno: Record<string, string> = { ...(process.env as Record<string, string>) };
  for (const clave of Object.keys(entorno)) if (clave.startsWith('AIRBNB_ICAL_')) delete entorno[clave];
  for (const id of new Set([...Object.keys(calendarios), ...caidos])) {
    entorno[`AIRBNB_ICAL_${id.toUpperCase().replaceAll('-', '_')}`] = `${urlServidor}/${id}.ics?t=secreto-ficticio`;
  }
  const emulador = process.env.FIRESTORE_EMULATOR_HOST ?? '127.0.0.1:8085';
  ultima = await new Promise((listo) => {
    execFile(
      'dart',
      ['run', 'bin/sincronizar_airbnb.dart', '--emulador', emulador, '--proyecto', PROYECTO, '--hoy', '2027-01-05'],
      { env: entorno, shell: process.platform === 'win32', timeout: 120_000 },
      (error, stdout, stderr) => listo({ codigo: error ? (typeof error.code === 'number' ? error.code : 1) : 0, salida: `${stdout}${stderr}` }),
    );
  });
}

Given(
  'que en Airbnb la {string} tiene una reserva del {string} al {string}',
  async ({}, nombre: string, llegada: string, salida: string) => agregar(nombre, { llegada, salida, tipo: 'reserva' }),
);

Given(
  'que en Airbnb la {string} tiene un bloqueo del {string} al {string}',
  async ({}, nombre: string, llegada: string, salida: string) => agregar(nombre, { llegada, salida, tipo: 'bloqueo' }),
);

When('en Airbnb se cancela la reserva de la {string} del {string}', async ({}, nombre: string, llegada: string) => {
  const id = IDS[nombre];
  calendarios[id] = (calendarios[id] ?? []).filter((e) => e.llegada !== llegada);
});

When('el calendario de Airbnb de la {string} no responde', async ({}, nombre: string) => {
  caidos.add(IDS[nombre]);
});

Given('que se sincronizaron los calendarios de Airbnb', async () => {
  await sincronizar();
  expect(ultima!.codigo, ultima!.salida).toBe(0);
});

When('se sincronizan los calendarios de Airbnb', async () => {
  await sincronizar();
});

Then('la sincronización termina bien', async () => {
  expect(ultima!.codigo, ultima!.salida).toBe(0);
});

Then('la sincronización termina con error para {string} sin mostrar el enlace', async ({}, id: string) => {
  expect(ultima!.codigo, ultima!.salida).not.toBe(0);
  expect(ultima!.salida).toContain(id);
  expect(ultima!.salida).not.toContain(urlServidor);
  expect(ultima!.salida).not.toContain('secreto-ficticio');
});

Then(
  'la noche {string} de {string} sigue siendo de la reserva {string}',
  async ({}, fecha: string, cabanaId: string, reservaId: string) => {
    const noche = (await noches())[`${cabanaId}_${fecha}`];
    expect(noche).toEqual({ cabanaId, fecha, reservaId });
  },
);

Then('las noches de Airbnb guardadas solo tienen cabaña, fecha y origen', async () => {
  const deAirbnb = Object.values(await noches()).filter((n) => n.origen === 'airbnb');
  expect(deAirbnb.length).toBeGreaterThan(0);
  for (const noche of deAirbnb) expect(Object.keys(noche).sort()).toEqual(['cabanaId', 'fecha', 'origen']);
});

function archivos(carpeta: string): string[] {
  return readdirSync(carpeta).flatMap((nombre) => {
    const ruta = join(carpeta, nombre);
    return statSync(ruta).isDirectory() ? archivos(ruta) : [ruta];
  });
}

Then('ningún archivo del sitio construido contiene {string}', async ({}, texto: string) => {
  const conTexto = archivos('build/jaspr').filter((ruta) => readFileSync(ruta).includes(texto));
  expect(conTexto).toEqual([]);
});
