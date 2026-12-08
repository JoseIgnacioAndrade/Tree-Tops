import { expect, type Page } from '@playwright/test';

// Ayudas para el calendario de disponibilidad (spec 003), compartidas por
// disponibilidad.steps.ts y panel.steps.ts.

const MESES = [
  'enero', 'febrero', 'marzo', 'abril', 'mayo', 'junio',
  'julio', 'agosto', 'septiembre', 'octubre', 'noviembre', 'diciembre',
];

/** "2027-01-20" → "20 de enero de 2027" (inicio del aria-label del botón del día). */
export function etiquetaDia(iso: string): string {
  const [anio, mes, dia] = iso.split('-').map(Number);
  return `${dia} de ${MESES[mes - 1]} de ${anio}`;
}

/** "20/01/2027" → "2027-01-20" */
export function isoDesde(ddmmaaaa: string): string {
  const [dia, mes, anio] = ddmmaaaa.split('/');
  return `${anio}-${mes}-${dia}`;
}

function nombreMes(iso: string): string {
  const [anio, mes] = iso.split('-').map(Number);
  return `${MESES[mes - 1]} ${anio}`;
}

/** "2027-01-10" → "10 ocupada, enero de 2027" (aria-label de un día ocupado, spec 009). */
function etiquetaDiaOcupado(iso: string): string {
  const [anio, mes, dia] = iso.split('-').map(Number);
  return `${dia} ocupada, ${MESES[mes - 1]} de ${anio}`;
}

/** El botón del día, libre ("20 de enero de 2027, …") u ocupado ("10 ocupada, enero de 2027"). */
export function botonDia(page: Page, iso: string) {
  return page.getByRole('button', { name: new RegExp(`^(${etiquetaDia(iso)},|${etiquetaDiaOcupado(iso)}(,|$))`) });
}

export function calendario(page: Page) {
  return page.locator('#disponibilidad');
}

/** Avanza con "Mes siguiente" hasta que se vea el mes de [iso]. Antes de cada
 * clic espera a que el mes actual esté dibujado: si se pulsa mientras carga,
 * los clics se acumulan y el calendario se pasa de largo. */
export async function irAlMes(page: Page, iso: string) {
  const objetivo = nombreMes(iso);
  const titulo = calendario(page).getByRole('heading', { level: 3 });
  for (let i = 0; i < 13; i++) {
    await expect(titulo).toBeVisible();
    const actual = (await titulo.textContent()) ?? '';
    if (actual === objetivo) return;
    await page.getByRole('button', { name: 'Mes siguiente' }).click();
    await expect(titulo).not.toHaveText(actual);
  }
  await expect(titulo).toHaveText(objetivo);
}
