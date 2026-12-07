// Capturas de pantalla para evidencias/ (no es una prueba de aceptación).
// Corre con `npm run capturas`, contra Firebase Emulator y con datos FICTICIOS
// (features/datos/). Las imágenes se guardan en evidencias/capturas/.
import { readFileSync } from 'node:fs';
import { test, type Page } from '@playwright/test';
import {
  borrarCuentas,
  borrarTodo,
  crearCuenta,
  guardarReserva,
  hacerFamilia,
  ocuparNoche,
} from '../features/soporte/emulador';

const ocupacion = JSON.parse(readFileSync('features/datos/ocupacion.json', 'utf-8')) as {
  ocupacion: { cabanaId: string; fecha: string; reservaId: string }[];
};
const panel = JSON.parse(readFileSync('features/datos/panel.json', 'utf-8')) as {
  cuentas: { correo: string; contrasena: string; familia: boolean }[];
  reservas: ({ id: string } & Record<string, string | number>)[];
};

const DIR = 'evidencias/capturas';

test.beforeAll(async () => {
  await borrarTodo();
  for (const n of ocupacion.ocupacion) await ocuparNoche(n.cabanaId, n.fecha, n.reservaId);
  await borrarCuentas();
  for (const c of panel.cuentas) {
    const uid = await crearCuenta(c.correo, c.contrasena);
    if (c.familia) await hacerFamilia(uid);
  }
  for (const { id, ...r } of panel.reservas) await guardarReserva(id, r);
});

test.beforeEach(async ({ page }) => {
  await page.clock.setFixedTime(new Date('2027-01-05T12:00:00'));
});

async function capturar(page: Page, nombre: string) {
  await page.screenshot({ path: `${DIR}/${nombre}.png`, fullPage: true });
}

test('inicio', async ({ page }) => {
  await page.goto('/');
  await capturar(page, '01-inicio');
});

test('catálogo de cabañas', async ({ page }) => {
  await page.goto('/cabanas');
  await capturar(page, '02-cabanas');
});

test('detalle con calendario de disponibilidad', async ({ page }) => {
  await page.goto('/cabanas/casa-del-arbol');
  await page.getByRole('heading', { level: 3, name: 'enero 2027', exact: true }).waitFor();
  await page.getByRole('button', { name: /^16 de enero de 2027,/ }).click();
  await page.getByRole('button', { name: /^21 de enero de 2027,/ }).click();
  await capturar(page, '03-detalle-calendario');
});

test('formulario de reserva', async ({ page }) => {
  await page.goto('/reservar?cabana=casa-del-arbol&llegada=2027-01-16&salida=2027-01-21');
  await page.getByLabel('Nombre', { exact: true }).waitFor();
  await page.getByRole('button', { name: 'Enviar solicitud' }).click();
  await capturar(page, '04-reserva-errores');
  await page.getByLabel('Nombre', { exact: true }).fill('Huésped de Prueba');
  await page.getByLabel('Correo electrónico', { exact: true }).fill('prueba@ejemplo.test');
  await page.getByLabel('Número de huéspedes', { exact: true }).fill('2');
  await page.getByRole('button', { name: 'Enviar solicitud' }).click();
  await page.locator('#reserva-confirmacion').waitFor();
  await capturar(page, '05-reserva-enviada');
});

test('panel de la familia', async ({ page }) => {
  await page.goto('/panel');
  await page.getByLabel('Correo electrónico').waitFor();
  await capturar(page, '06-panel-inicio-sesion');
  const familia = panel.cuentas.find((c) => c.familia)!;
  await page.getByLabel('Correo electrónico').fill(familia.correo);
  await page.getByLabel('Contraseña').fill(familia.contrasena);
  await page.getByRole('button', { name: 'Iniciar sesión' }).click();
  await page.getByRole('heading', { name: /Pendientes/ }).waitFor();
  await capturar(page, '07-panel-solicitudes');
  await page
    .getByRole('article')
    .filter({ has: page.getByRole('heading', { name: 'Huésped Dos' }) })
    .getByRole('button', { name: 'Aprobar' })
    .click();
  await page.getByRole('button', { name: 'Sí, aprobar' }).click();
  await page.getByText(/No se puede aprobar/).waitFor();
  await capturar(page, '08-panel-conflicto-overbooking');
});
