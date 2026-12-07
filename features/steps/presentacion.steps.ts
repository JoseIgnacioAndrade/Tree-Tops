import AxeBuilder from '@axe-core/playwright';
import { expect } from '@playwright/test';
import { createBdd } from 'playwright-bdd';

// Steps de la spec 006 (presentación visual). Los de tarjetas ("la cabaña …
// muestra …") y los comunes vienen de cabanas.steps.ts y comunes.steps.ts.

const { Given, When, Then } = createBdd();

Given('que uso un celular de {int} px de ancho', async ({ page }, ancho: number) => {
  await page.setViewportSize({ width: ancho, height: 800 });
});

When('presiono Tab', async ({ page }) => {
  await page.keyboard.press('Tab');
});

Then('veo un único título principal', async ({ page }) => {
  await expect(page.getByRole('heading', { level: 1 })).toHaveCount(1);
});

Then('el enlace {string} lleva a {string}', async ({ page }, texto: string, destino: string) => {
  const enlace = page.getByRole('main').getByRole('link', { name: texto, exact: true }).first();
  await expect(enlace).toBeVisible();
  await expect(enlace).toHaveAttribute('href', destino);
});

Then('la sección {string} tiene {int} cabañas', async ({ page }, titulo: string, cantidad: number) => {
  const seccion = page.locator('section', { has: page.getByRole('heading', { name: titulo, exact: true }) });
  await expect(seccion.getByRole('article')).toHaveCount(cantidad);
});

Then('el pie de página tiene los enlaces {string} y {string}', async ({ page }, uno: string, dos: string) => {
  const pie = page.getByRole('contentinfo');
  await expect(pie.getByRole('link', { name: uno, exact: true })).toBeVisible();
  await expect(pie.getByRole('link', { name: dos, exact: true })).toBeVisible();
});

Then('la página no tiene desplazamiento horizontal', async ({ page }) => {
  const sobra = await page.evaluate(() => document.documentElement.scrollWidth - document.documentElement.clientWidth);
  expect(sobra, 'el contenido no debe ser más ancho que la pantalla').toBeLessThanOrEqual(0);
});

Then('el foco está en un enlace del encabezado y se ve el indicador de foco', async ({ page }) => {
  const foco = page.locator(':focus');
  await expect(foco).toHaveCount(1);
  expect(await foco.evaluate((e) => e.tagName)).toBe('A');
  expect(await foco.evaluate((e) => !!e.closest('header'))).toBe(true);
  const contorno = await foco.evaluate((e) => getComputedStyle(e).outlineStyle);
  expect(contorno, 'el enlace enfocado debe mostrar un contorno').not.toBe('none');
});

Then('la revisión de accesibilidad no encuentra problemas', async ({ page }) => {
  const resultado = await new AxeBuilder({ page }).withTags(['wcag2a', 'wcag2aa', 'wcag21a', 'wcag21aa']).analyze();
  const resumen = resultado.violations.map((v) => `${v.id}: ${v.nodes.map((n) => n.target.join(' ')).join(', ')}`);
  expect(resumen, 'problemas de accesibilidad encontrados por axe').toEqual([]);
});
