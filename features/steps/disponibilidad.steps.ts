import { readFileSync } from 'node:fs';
import { expect, type Page } from '@playwright/test';
import { createBdd } from 'playwright-bdd';

const { Given, When, Then } = createBdd();

const MESES = [
  'enero', 'febrero', 'marzo', 'abril', 'mayo', 'junio',
  'julio', 'agosto', 'septiembre', 'octubre', 'noviembre', 'diciembre',
];

/** "2027-01-20" → "20 de enero de 2027" (inicio del aria-label del botón del día). */
function etiquetaDia(iso: string): string {
  const [anio, mes, dia] = iso.split('-').map(Number);
  return `${dia} de ${MESES[mes - 1]} de ${anio}`;
}

/** "20/01/2027" → "2027-01-20" */
function isoDesde(ddmmaaaa: string): string {
  const [dia, mes, anio] = ddmmaaaa.split('/');
  return `${anio}-${mes}-${dia}`;
}

function nombreMes(iso: string): string {
  const [anio, mes] = iso.split('-').map(Number);
  return `${MESES[mes - 1]} ${anio}`;
}

function botonDia(page: Page, iso: string) {
  return page.getByRole('button', { name: new RegExp(`^${etiquetaDia(iso)},`) });
}

function calendario(page: Page) {
  return page.locator('#disponibilidad');
}

/** Avanza con "Mes siguiente" hasta que se vea el mes de [iso]. */
async function irAlMes(page: Page, iso: string) {
  const titulo = calendario(page).getByRole('heading', { name: nombreMes(iso), exact: true });
  for (let i = 0; i < 13 && !(await titulo.isVisible()); i++) {
    await page.getByRole('button', { name: 'Mes siguiente' }).click();
  }
  await expect(titulo).toBeVisible();
}

const RUTA_BATCH_GET = '**/documents:batchGet';

Given('que hoy es {string}', async ({ page }, fecha: string) => {
  await page.clock.setFixedTime(new Date(`${fecha}T12:00:00`));
});

Given('que la disponibilidad no responde', async ({ page }) => {
  await page.route(RUTA_BATCH_GET, (ruta) => ruta.abort('internetdisconnected'));
});

When('la disponibilidad vuelve a responder', async ({ page }) => {
  await page.unroute(RUTA_BATCH_GET);
});

Then('veo el calendario de {string}', async ({ page }, mes: string) => {
  await expect(calendario(page).getByRole('heading', { name: mes, exact: true })).toBeVisible();
});

Then('el día {string} aparece como {string}', async ({ page }, iso: string, estado: string) => {
  await expect(botonDia(page, iso)).toContainText(estado);
});

Then('el día {string} no aparece como {string}', async ({ page }, iso: string, estado: string) => {
  await expect(botonDia(page, iso)).toBeVisible();
  await expect(botonDia(page, iso)).not.toContainText(estado);
});

Then('el día {string} no se puede seleccionar', async ({ page }, iso: string) => {
  await expect(botonDia(page, iso)).toBeDisabled();
});

When('selecciono del {string} al {string}', async ({ page }, llegada: string, salida: string) => {
  await irAlMes(page, llegada);
  await botonDia(page, llegada).click();
  await irAlMes(page, salida);
  await botonDia(page, salida).click();
});

Then('el botón {string} está activado', async ({ page }, texto: string) => {
  await expect(page.getByRole('button', { name: texto })).toBeEnabled();
});

Then('el botón {string} está desactivado', async ({ page }, texto: string) => {
  await expect(page.getByRole('button', { name: texto })).toBeDisabled();
});

/** Presiona Tab hasta que el aria-label del elemento con foco cumpla [patron]. */
async function tabHasta(page: Page, patron: RegExp) {
  for (let i = 0; i < 120; i++) {
    const etiqueta = await page.evaluate(() => document.activeElement?.getAttribute('aria-label') ?? '');
    if (patron.test(etiqueta)) return;
    await page.keyboard.press('Tab');
  }
  throw new Error(`Con Tab no se llegó a ${patron}`);
}

When('llevo el foco al calendario con el teclado', async ({ page }) => {
  await expect(calendario(page).getByRole('button').first()).toBeVisible();
  // Primer día habilitado del calendario (los días pasados no reciben foco).
  await tabHasta(page, /^\d+ de [a-z]+ de \d{4},/);
});

When('elijo con el teclado del {string} al {string}', async ({ page }, llegada: string, salida: string) => {
  await tabHasta(page, new RegExp(`^${etiquetaDia(llegada)},`));
  await page.keyboard.press('Enter');
  await tabHasta(page, new RegExp(`^${etiquetaDia(salida)},`));
  await page.keyboard.press('Enter');
});

const cabanas = JSON.parse(readFileSync('content/cabanas.json', 'utf-8')) as {
  cabanas: { id: string; nombre: string }[];
};

// Hasta que exista la spec 004, la reserva recibe la cabaña y las fechas por la URL.
Then(
  'la reserva tiene cargada la cabaña {string} del {string} al {string}',
  async ({ page }, nombre: string, llegada: string, salida: string) => {
    const id = cabanas.cabanas.find((c) => c.nombre === nombre)?.id;
    expect(id, `no hay una cabaña llamada ${nombre}`).toBeTruthy();
    const parametros = new URL(page.url()).searchParams;
    expect(parametros.get('cabana')).toBe(id);
    expect(parametros.get('llegada')).toBe(isoDesde(llegada));
    expect(parametros.get('salida')).toBe(isoDesde(salida));
  },
);
