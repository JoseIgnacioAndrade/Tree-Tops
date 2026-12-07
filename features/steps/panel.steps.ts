import { readFileSync } from 'node:fs';
import { expect, type Locator, type Page } from '@playwright/test';
import { createBdd } from 'playwright-bdd';
import { botonDia, irAlMes } from '../soporte/calendario';

const { Given, When, Then } = createBdd();

const panel = JSON.parse(readFileSync('features/datos/panel.json', 'utf-8')) as {
  cuentas: { correo: string; contrasena: string; familia: boolean }[];
};

function contrasenaDe(correo: string): string {
  const cuenta = panel.cuentas.find((c) => c.correo === correo);
  if (!cuenta) throw new Error(`No hay una cuenta ficticia ${correo} en features/datos/panel.json`);
  return cuenta.contrasena;
}

async function iniciarSesion(page: Page, correo: string, contrasena: string) {
  const formulario = page.getByRole('form', { name: 'Iniciar sesión' });
  await formulario.getByLabel('Correo electrónico', { exact: true }).fill(correo);
  await formulario.getByLabel('Contraseña', { exact: true }).fill(contrasena);
  await formulario.getByRole('button', { name: 'Iniciar sesión' }).click();
}

/** Sección "Pendientes", "Aprobadas" o "Rechazadas" (su título lleva la cantidad). */
function seccion(page: Page, nombre: string) {
  return page.getByRole('region', { name: new RegExp(`^${nombre}`) });
}

/** La solicitud de [nombre] dentro de una sección. El `has` se evalúa dentro de
 * cada `article`, así que se construye desde la página y no desde la sección. */
function solicitudDe(lista: Locator, nombre: string) {
  return lista
    .locator('article')
    .filter({ has: lista.page().getByRole('heading', { level: 3, name: nombre, exact: true }) });
}

function escapar(texto: string) {
  return texto.replace(/[.*+?^${}()|[\]\\]/g, '\\$&');
}

Then('veo el formulario {string}', async ({ page }, nombre: string) => {
  await expect(page.getByRole('form', { name: nombre })).toBeVisible();
});

Then('no veo ninguna solicitud', async ({ page }) => {
  await expect(page.locator('article')).toHaveCount(0);
});

When('inicio sesión con {string} y una contraseña incorrecta', async ({ page }, correo: string) => {
  await iniciarSesion(page, correo, 'contrasena-incorrecta');
});

When('inicio sesión como {string}', async ({ page }, correo: string) => {
  await iniciarSesion(page, correo, contrasenaDe(correo));
});

Given('que inicié sesión como familia', async ({ page }) => {
  const familia = panel.cuentas.find((c) => c.familia)!;
  await page.goto('/panel');
  await iniciarSesion(page, familia.correo, familia.contrasena);
  await expect(seccion(page, 'Pendientes')).toBeVisible();
});

Then('veo {int} solicitudes pendientes', async ({ page }, cantidad: number) => {
  await expect(seccion(page, 'Pendientes').locator('article')).toHaveCount(cantidad);
});

Then('la primera solicitud es de {string}', async ({ page }, nombre: string) => {
  await expect(
    seccion(page, 'Pendientes').locator('article').first().getByRole('heading', { level: 3 }),
  ).toHaveText(nombre);
});

Then(
  'cada solicitud muestra cabaña, fechas, noches, huéspedes, nombre, contacto y mensaje',
  async ({ page }) => {
    const solicitudes = seccion(page, 'Pendientes').locator('article');
    await expect(solicitudes.first()).toBeVisible();
    for (const solicitud of await solicitudes.all()) {
      await expect(solicitud.getByRole('heading', { level: 3 })).not.toBeEmpty(); // nombre
      await expect(solicitud.locator('dt')).toHaveText(['Cabaña', 'Fechas', 'Noches', 'Huéspedes', 'Contacto', 'Mensaje']);
      for (const valor of await solicitud.locator('dd').all()) await expect(valor).not.toBeEmpty();
    }
  },
);

When('pulso {string} en la solicitud de {string}', async ({ page }, boton: string, nombre: string) => {
  await solicitudDe(seccion(page, 'Pendientes'), nombre).getByRole('button', { name: boton, exact: true }).click();
});

Then('se me pide confirmar {string}', async ({ page }, pregunta: string) => {
  await expect(page.getByRole('alertdialog', { name: pregunta })).toBeVisible();
});

When('acepto la confirmación', async ({ page }) => {
  await page.getByRole('alertdialog').getByRole('button', { name: /^Sí, / }).click();
});

When('cancelo la confirmación', async ({ page }) => {
  await page.getByRole('alertdialog').getByRole('button', { name: 'Cancelar' }).click();
  await expect(page.getByRole('alertdialog')).toHaveCount(0);
});

Then('la solicitud de {string} aparece en {string}', async ({ page }, nombre: string, lista: string) => {
  await expect(solicitudDe(seccion(page, lista), nombre)).toBeVisible();
});

Then('la solicitud de {string} sigue en las pendientes', async ({ page }, nombre: string) => {
  await expect(solicitudDe(seccion(page, 'Pendientes'), nombre)).toBeVisible();
});

Then('veo un texto que empieza con {string}', async ({ page }, inicio: string) => {
  await expect(page.getByText(new RegExp(`^${escapar(inicio)}`)).first()).toBeVisible();
});

Then('en {string} el día {string} aparece como {string}', async ({ page }, ruta: string, iso: string, estado: string) => {
  await page.goto(ruta);
  await irAlMes(page, iso);
  await expect(botonDia(page, iso)).toContainText(estado);
});

Then(
  'en {string} el día {string} no aparece como {string}',
  async ({ page }, ruta: string, iso: string, estado: string) => {
    await page.goto(ruta);
    await irAlMes(page, iso);
    await expect(botonDia(page, iso)).toBeVisible();
    await expect(botonDia(page, iso)).not.toContainText(estado);
  },
);
