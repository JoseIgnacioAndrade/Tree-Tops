import { expect } from '@playwright/test';
import { createBdd } from 'playwright-bdd';

// Steps de la spec 008. "Selecciono…", "el botón … está desactivado" y la
// solicitud de reserva vienen de disponibilidad.steps.ts y reserva.steps.ts.

const { Then } = createBdd();

Then(
  'el enlace {string} abre en una pestaña nueva {string}',
  async ({ page }, texto: string, destino: string) => {
    const enlace = page.getByRole('link', { name: texto });
    await expect(enlace).toBeVisible();
    await expect(enlace).toHaveAttribute('href', destino);
    await expect(enlace).toHaveAttribute('target', '_blank');
    await expect(enlace).toHaveAttribute('rel', /noopener/);
    await expect(enlace).toHaveAccessibleName(/se abre en una pestaña nueva/);
  },
);

Then('no veo el enlace {string}', async ({ page }, texto: string) => {
  await expect(page.getByRole('link', { name: texto })).toHaveCount(0);
});
