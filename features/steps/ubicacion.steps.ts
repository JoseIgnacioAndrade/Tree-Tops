import { expect } from '@playwright/test';
import { createBdd } from 'playwright-bdd';

// Steps de la spec 010 (ubicación de las cabañas).

const { Then } = createBdd();

const seccion = (page: import('@playwright/test').Page, titulo: string) =>
  page.locator('section', { has: page.getByRole('heading', { name: titulo, exact: true }) });

Then('la sección {string} muestra {string}', async ({ page }, titulo: string, texto: string) => {
  await expect(seccion(page, titulo).getByText(texto, { exact: true })).toBeVisible();
});

Then('la sección {string} avisa que es una ubicación aproximada', async ({ page }, titulo: string) => {
  await expect(seccion(page, titulo).getByText(/aproximada/i)).toBeVisible();
});

Then(
  'el enlace {string} abre Google Maps con {string} en una pestaña nueva',
  async ({ page }, texto: string, lugar: string) => {
    const enlace = page.getByRole('link', { name: new RegExp(`^${texto}`) });
    await expect(enlace).toBeVisible();
    const href = (await enlace.getAttribute('href')) ?? '';
    const url = new URL(href);
    expect(url.origin + url.pathname).toBe('https://www.google.com/maps/search/');
    expect(url.searchParams.get('api')).toBe('1');
    expect(url.searchParams.get('query')).toBe(lugar);
    await expect(enlace).toHaveAttribute('target', '_blank');
    await expect(enlace).toHaveAttribute('rel', 'noopener noreferrer');
    await expect(enlace).toHaveAccessibleName(/pestaña nueva/);
  },
);

Then('la tarjeta de {string} muestra {string}', async ({ page }, nombre: string, texto: string) => {
  const tarjeta = page.getByRole('article').filter({ has: page.getByRole('link', { name: nombre, exact: true }) });
  await expect(tarjeta.getByText(texto, { exact: true })).toBeVisible();
});

Then('la descripción para buscadores menciona {string}', async ({ page }, texto: string) => {
  await expect(page.locator('head meta[name="description"]')).toHaveAttribute('content', new RegExp(texto));
});
