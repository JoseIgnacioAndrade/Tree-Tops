import { expect, type Page } from '@playwright/test';
import { createBdd } from 'playwright-bdd';

const { Given, Then } = createBdd();

const CAPACIDAD = /Hasta \d+ huéspedes|Capacidad por confirmar/;

function tarjeta(page: Page, nombre: string) {
  return page.getByRole('article').filter({ has: page.getByRole('heading', { name: nombre, exact: true }) });
}

function seccion(page: Page, titulo: string) {
  return page.locator('section', { has: page.getByRole('heading', { name: titulo, exact: true }) });
}

Given('que abro la página {string} aunque no exista', async ({ page }, ruta: string) => {
  await page.goto(ruta);
});

Then('veo {int} cabañas', async ({ page }, cantidad: number) => {
  await expect(page.getByRole('main').getByRole('article')).toHaveCount(cantidad);
});

Then('la cabaña {string} muestra una foto con texto alternativo', async ({ page }, nombre: string) => {
  const foto = tarjeta(page, nombre).getByRole('img').first();
  await expect(foto).toBeVisible();
  await expect(foto).toHaveAttribute('alt', /\S+/);
});

Then('la cabaña {string} muestra su capacidad', async ({ page }, nombre: string) => {
  await expect(tarjeta(page, nombre).getByText(CAPACIDAD)).toBeVisible();
});

Then('la cabaña {string} muestra el precio {string}', async ({ page }, nombre: string, precio: string) => {
  await expect(tarjeta(page, nombre).getByText(precio, { exact: true })).toBeVisible();
});

Then('veo la descripción de la cabaña', async ({ page }) => {
  const parrafo = seccion(page, 'Descripción').locator('p').first();
  await expect(parrafo).toBeVisible();
  await expect(parrafo).not.toBeEmpty();
});

Then('veo la capacidad de la cabaña', async ({ page }) => {
  await expect(page.getByRole('main').getByText(CAPACIDAD).first()).toBeVisible();
});

Then('veo la lista de comodidades', async ({ page }) => {
  const elementos = seccion(page, 'Comodidades').getByRole('listitem');
  await expect(elementos.first()).toBeVisible();
});

Then('todas las fotos tienen texto alternativo', async ({ page }) => {
  const fotos = page.getByRole('main').locator('img');
  const cantidad = await fotos.count();
  expect(cantidad, 'debe haber al menos una foto').toBeGreaterThan(0);
  for (let i = 0; i < cantidad; i++) {
    await expect(fotos.nth(i)).toHaveAttribute('alt', /\S+/);
  }
});

Then('veo la sección de disponibilidad', async ({ page }) => {
  // La sección debe estar en la página de una cabaña, no en otra página.
  await expect(page).toHaveURL(/\/cabanas\/[a-z0-9-]+#disponibilidad$/);
  await expect(page.getByRole('heading', { name: 'Disponibilidad', exact: true })).toBeVisible();
});

Then('el título de la pestaña es {string}', async ({ page }, titulo: string) => {
  await expect(page).toHaveTitle(titulo);
});

Then('veo el enlace {string} en la navegación', async ({ page }, texto: string) => {
  await expect(page.getByRole('navigation').getByRole('link', { name: texto, exact: true })).toBeVisible();
});
