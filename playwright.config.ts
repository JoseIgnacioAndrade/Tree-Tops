import { defineConfig, devices } from '@playwright/test';
import { defineBddConfig } from 'playwright-bdd';

// Escenarios BDD: features/*.feature (Gherkin en español) + features/steps/*.ts
// Las características marcadas con @pendiente todavía no se ejecutan.
const testDir = defineBddConfig({
  features: 'features/*.feature',
  steps: 'features/steps/*.ts',
  tags: 'not @pendiente',
});

const PUERTO = 8080;
const esCI = !!process.env.CI;

export default defineConfig({
  testDir,
  fullyParallel: true,
  forbidOnly: esCI,
  retries: esCI ? 1 : 0,
  reporter: esCI ? [['list'], ['html', { open: 'never' }]] : 'list',
  use: {
    baseURL: `http://localhost:${PUERTO}`,
    trace: 'on-first-retry',
  },
  projects: [{ name: 'chromium', use: { ...devices['Desktop Chrome'] } }],
  webServer: {
    // En CI se prueba el sitio ya construido (build/jaspr); en local, el servidor de desarrollo.
    command: esCI ? `npx serve build/jaspr -l ${PUERTO}` : 'jaspr serve',
    url: `http://localhost:${PUERTO}`,
    reuseExistingServer: !esCI,
    timeout: 180_000,
  },
});
