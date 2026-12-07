// Convierte una foto (jpg/png) a .webp con el Chromium de Playwright, sin instalar nada más.
// Uso: node scripts/a-webp.mjs entrada.jpg web/images/cabanas/nombre.webp [anchoMax=1920] [calidad=0.8]
import { chromium } from '@playwright/test';
import { readFileSync, writeFileSync } from 'node:fs';
const [, , entrada, salida, anchoMax = '1920', calidad = '0.8'] = process.argv;
const b64 = readFileSync(entrada).toString('base64');
const navegador = await chromium.launch();
const pagina = await navegador.newPage();
const res = await pagina.evaluate(async ({ b64, anchoMax, calidad }) => {
  const img = new Image(); img.src = 'data:image/*;base64,' + b64; await img.decode();
  const k = Math.min(1, anchoMax / img.naturalWidth);
  const c = document.createElement('canvas');
  c.width = Math.round(img.naturalWidth * k); c.height = Math.round(img.naturalHeight * k);
  c.getContext('2d').drawImage(img, 0, 0, c.width, c.height);
  return { url: c.toDataURL('image/webp', calidad), w: c.width, h: c.height };
}, { b64, anchoMax: Number(anchoMax), calidad: Number(calidad) });
writeFileSync(salida, Buffer.from(res.url.split(',')[1], 'base64'));
console.log(`${salida}: ${res.w}x${res.h}`);
await navegador.close();
