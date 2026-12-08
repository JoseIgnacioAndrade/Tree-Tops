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

// Criterios 9 y 10: portada que rota entre las fotos de las cabañas.
const fotosPortada = (page: import('@playwright/test').Page) => page.locator('.portada-fotos img');

Given('que el usuario prefiere reducir el movimiento', async ({ page }) => {
  await page.emulateMedia({ reducedMotion: 'reduce' });
});

When('marco la casilla {string}', async ({ page }, etiqueta: string) => {
  // La casilla está oculta a la vista: se marca con su etiqueta, como un usuario.
  await page.locator('label', { hasText: etiqueta }).click();
  await expect(page.getByLabel(etiqueta)).toBeChecked();
});

Then('la portada tiene {int} fotos con texto alternativo', async ({ page }, cantidad: number) => {
  await expect(fotosPortada(page)).toHaveCount(cantidad);
  for (let i = 0; i < cantidad; i++) {
    await expect(fotosPortada(page).nth(i)).toHaveAttribute('alt', /\S+/);
  }
});

async function animaciones(page: import('@playwright/test').Page) {
  return fotosPortada(page).evaluateAll((imgs) =>
    imgs.map((img) => ({ nombre: getComputedStyle(img).animationName, estado: getComputedStyle(img).animationPlayState })),
  );
}

Then('las fotos de la portada se van turnando', async ({ page }) => {
  for (const a of await animaciones(page)) {
    expect(a.nombre).not.toBe('none');
    expect(a.estado).toBe('running');
  }
});

Then('las fotos de la portada están en pausa', async ({ page }) => {
  for (const a of await animaciones(page)) expect(a.estado).toBe('paused');
});

Then('las fotos de la portada están quietas', async ({ page }) => {
  for (const a of await animaciones(page)) expect(a.nombre).toBe('none');
  await expect(fotosPortada(page).first()).toHaveCSS('opacity', '1');
});

// Criterio 11: logo en el encabezado y como ícono de la pestaña.
Then('el encabezado muestra el logo con texto alternativo como enlace al inicio', async ({ page }) => {
  const logo = page.getByRole('banner').locator('a[href="/"] img');
  await expect(logo).toBeVisible();
  await expect(logo).toHaveAttribute('alt', /\S+/);
  await expect(logo).toHaveAttribute('src', /logo-tree-tops/);
  expect(await logo.evaluate((img: HTMLImageElement) => img.naturalWidth), 'el logo debe cargar').toBeGreaterThan(0);
});

Then('la pestaña usa el logo como ícono', async ({ page, request }) => {
  const icono = page.locator('head link[rel="icon"]');
  await expect(icono).toHaveAttribute('href', /favicon\.ico/);
  const respuesta = await request.get(new URL((await icono.getAttribute('href'))!, page.url()).toString());
  expect(respuesta.ok()).toBe(true);
  await expect(page.locator('head link[rel="apple-touch-icon"]')).toHaveAttribute('href', /logo-tree-tops-180\.png/);
});

// Criterio 12: portada dividida (texto y fotos nunca se superponen).
async function cajasPortada(page: import('@playwright/test').Page) {
  const texto = await page.locator('.portada-contenido').boundingBox();
  const fotos = await page.locator('.portada-fotos').boundingBox();
  expect(texto, 'el texto de la portada debe verse').not.toBeNull();
  expect(fotos, 'las fotos de la portada deben verse').not.toBeNull();
  return { texto: texto!, fotos: fotos! };
}

Then('el texto de la portada está a la izquierda de las fotos, sin taparlas', async ({ page }) => {
  const { texto, fotos } = await cajasPortada(page);
  expect(texto.x + texto.width).toBeLessThanOrEqual(fotos.x);
});

Then('las fotos de la portada están arriba del texto, sin taparlo', async ({ page }) => {
  const { texto, fotos } = await cajasPortada(page);
  expect(fotos.y + fotos.height).toBeLessThanOrEqual(texto.y);
});
