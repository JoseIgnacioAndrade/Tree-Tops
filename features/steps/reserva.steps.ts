import { expect, type Page } from '@playwright/test';
import { createBdd } from 'playwright-bdd';
import { diaSiguiente, ocuparNoche, solicitudes } from '../soporte/emulador';

const { Given, When, Then } = createBdd();

/** Lo que se escribió en cada campo, para comprobar que se conserva (criterio 7). */
const escritos = new WeakMap<Page, Map<string, string>>();

function campo(page: Page, etiqueta: string) {
  return page.getByLabel(etiqueta, { exact: true });
}

async function escribir(page: Page, etiqueta: string, texto: string) {
  await campo(page, etiqueta).fill(texto);
  const mapa = escritos.get(page) ?? new Map<string, string>();
  mapa.set(etiqueta, texto);
  escritos.set(page, mapa);
}

/** Datos ficticios (nunca datos reales de personas). */
const DATOS_FICTICIOS: [string, string][] = [
  ['Nombre', 'Huésped Ficticio'],
  ['Correo electrónico', 'huesped@ejemplo.test'],
  ['Número de huéspedes', '2'],
];

const RUTA_COMMIT = '**/documents:commit';

Given('que el guardado de solicitudes no responde', async ({ page }) => {
  await page.route(RUTA_COMMIT, (ruta) => ruta.abort('internetdisconnected'));
});

Given(
  'que las noches del {string} al {string} se ocupan en {string}',
  async ({}, llegada: string, salida: string, cabanaId: string) => {
    for (let noche = llegada; noche < salida; noche = diaSiguiente(noche)) {
      await ocuparNoche(cabanaId, noche, 'reserva-ficticia-bdd');
    }
  },
);

When('escribo {string} en el campo {string}', async ({ page }, texto: string, etiqueta: string) => {
  await escribir(page, etiqueta, texto);
});

When('completo el formulario con datos ficticios válidos', async ({ page }) => {
  for (const [etiqueta, texto] of DATOS_FICTICIOS) await escribir(page, etiqueta, texto);
});

When('hago doble clic en el botón {string}', async ({ page }, texto: string) => {
  await page.getByRole('button', { name: texto }).dblclick();
});

Then(
  'veo los campos {string}, {string}, {string}, {string} y {string}',
  async ({ page }, a: string, b: string, c: string, d: string, e: string) => {
    for (const etiqueta of [a, b, c, d, e]) await expect(campo(page, etiqueta)).toBeVisible();
  },
);

Then('veo el error {string} junto al campo {string}', async ({ page }, error: string, etiqueta: string) => {
  // "Junto al campo" = el error es la descripción accesible del campo (aria-describedby).
  await expect(campo(page, etiqueta)).toHaveAttribute('aria-invalid', 'true');
  await expect(campo(page, etiqueta)).toHaveAccessibleDescription(error);
  await expect(page.getByText(error, { exact: true })).toBeVisible();
});

Then('el foco está en el campo {string}', async ({ page }, etiqueta: string) => {
  await expect(campo(page, etiqueta)).toBeFocused();
});

Then('el campo {string} conserva lo que escribí', async ({ page }, etiqueta: string) => {
  const esperado = escritos.get(page)?.get(etiqueta);
  expect(esperado, `no se escribió nada en "${etiqueta}"`).toBeDefined();
  await expect(campo(page, etiqueta)).toHaveValue(esperado!);
});

Then('no se creó ninguna solicitud', async () => {
  expect(await solicitudes()).toHaveLength(0);
});

Then(
  'existe {int} solicitud {string} para {string} del {string} al {string}',
  async ({ page }, cantidad: number, estado: string, cabanaId: string, llegada: string, salida: string) => {
    // Primero espera a que termine el envío; luego cuenta (así un segundo envío tardío también se vería).
    await expect(page.getByText('¡Solicitud enviada!')).toBeVisible();
    const coincidentes = (await solicitudes()).filter(
      (s) => s.estado === estado && s.cabanaId === cabanaId && s.llegada === llegada && s.salida === salida,
    );
    expect(coincidentes).toHaveLength(cantidad);
  },
);
