import { expect } from '@playwright/test';
import { createBdd } from 'playwright-bdd';

const { Given, When, Then } = createBdd();

Given('que abro la página de inicio', async ({ page }) => {
  const respuesta = await page.goto('/');
  expect(respuesta?.ok(), 'la página de inicio debe responder 2xx').toBeTruthy();
});

Given('que abro la página {string}', async ({ page }, ruta: string) => {
  const respuesta = await page.goto(ruta);
  expect(respuesta?.ok(), `la página ${ruta} debe responder 2xx`).toBeTruthy();
});

When('hago clic en el enlace {string}', async ({ page }, texto: string) => {
  await page.getByRole('link', { name: texto }).first().click();
});

When('hago clic en el botón {string}', async ({ page }, texto: string) => {
  await page.getByRole('button', { name: texto }).first().click();
});

Then('la página tiene contenido visible', async ({ page }) => {
  await expect(page.locator('body')).not.toBeEmpty();
});

Then('veo el título principal {string}', async ({ page }, titulo: string) => {
  await expect(page.getByRole('heading', { level: 1 })).toHaveText(titulo);
});

Then('veo el texto {string}', async ({ page }, texto: string) => {
  await expect(page.getByText(texto).first()).toBeVisible();
});

Then('estoy en la página {string}', async ({ page }, ruta: string) => {
  // Compara solo la ruta: sin parámetros (?…) ni ancla (#…).
  await expect.poll(() => new URL(page.url()).pathname.replace(/\/$/, '') || '/').toBe(ruta);
});

Then('veo el enlace {string}', async ({ page }, texto: string) => {
  await expect(page.getByRole('link', { name: texto, exact: true }).first()).toBeVisible();
});
