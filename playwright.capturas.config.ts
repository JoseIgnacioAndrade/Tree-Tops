import { defineConfig, devices } from '@playwright/test';

// Genera las capturas de evidencias/ (npm run capturas) sobre el sitio construido:
// ejecuta antes `jaspr build`. No forma parte del CI.
const PUERTO = 8080;

export default defineConfig({
  testDir: 'evidencias',
  testMatch: 'capturas.spec.ts',
  workers: 1,
  timeout: 90_000,
  reporter: 'list',
  use: { baseURL: `http://localhost:${PUERTO}`, viewport: { width: 1280, height: 800 } },
  projects: [{ name: 'chromium', use: { ...devices['Desktop Chrome'], viewport: { width: 1280, height: 800 } } }],
  webServer: {
    command: `npx serve build/jaspr -l ${PUERTO}`,
    url: `http://localhost:${PUERTO}`,
    reuseExistingServer: false,
    timeout: 180_000,
  },
});
