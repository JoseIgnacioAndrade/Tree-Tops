import { expect } from '@playwright/test';
import { createBdd } from 'playwright-bdd';

const { Then } = createBdd();

Then('veo una imagen principal con texto alternativo', async ({ page }) => {
  const imagen = page.locator('main img, header img').first();
  await expect(imagen).toBeVisible();
  await expect(imagen).toHaveAttribute('alt', /\S+/);
});
