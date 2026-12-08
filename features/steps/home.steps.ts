import { expect } from '@playwright/test';
import { createBdd } from 'playwright-bdd';

const { Then } = createBdd();

Then('veo una imagen principal con texto alternativo', async ({ page }) => {
  const imagen = page.locator('main img, header img').first();
  await expect(imagen).toBeVisible();
  await expect(imagen).toHaveAttribute('alt', /\S+/);
});

Then('veo la frase principal del lodge', async ({ page }) => {
  // La frase es el primer párrafo después del h1 de la página.
  const frase = page.locator('main h1 + p');
  await expect(frase).toBeVisible();
  await expect(frase).not.toBeEmpty();
});

Then('el título de la pestaña contiene {string}', async ({ page }, texto: string) => {
  expect(await page.title()).toContain(texto);
});

Then('la página tiene una meta description', async ({ page }) => {
  await expect(page.locator('meta[name="description"]')).toHaveAttribute('content', /\S+/);
});
