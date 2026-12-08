// Genera los archivos del logo a partir de la imagen original (jpg/png), con el
// Chromium de Playwright: recorta el círculo del logo (lo de afuera queda
// transparente) y lo guarda en los tamaños que usa el sitio.
// Uso: node scripts/logo.mjs "ruta/al/logo.jpeg"
//   web/images/logo-tree-tops.webp       encabezado y pie (256 px)
//   web/images/logo-tree-tops-180.png    ícono para la pantalla de inicio del celular
//   web/favicon.ico                      ícono de la pestaña (16, 32 y 48 px)
import { chromium } from '@playwright/test';
import { readFileSync, writeFileSync } from 'node:fs';

const [, , entrada] = process.argv;
if (!entrada) throw new Error('Uso: node scripts/logo.mjs ruta/al/logo.jpeg');

const navegador = await chromium.launch();
const pagina = await navegador.newPage();
const salidas = await pagina.evaluate(
  async ({ b64 }) => {
    const img = new Image();
    img.src = 'data:image/*;base64,' + b64;
    await img.decode();
    const base = document.createElement('canvas');
    base.width = img.naturalWidth;
    base.height = img.naturalHeight;
    const ctx = base.getContext('2d');
    ctx.drawImage(img, 0, 0);
    const { data } = ctx.getImageData(0, 0, base.width, base.height);

    // Caja de lo que no es fondo blanco: el anillo café es lo más externo.
    let x0 = base.width, y0 = base.height, x1 = 0, y1 = 0;
    for (let y = 0; y < base.height; y++) {
      for (let x = 0; x < base.width; x++) {
        const i = (y * base.width + x) * 4;
        if (Math.min(data[i], data[i + 1], data[i + 2]) < 200) {
          if (x < x0) x0 = x; if (x > x1) x1 = x; if (y < y0) y0 = y; if (y > y1) y1 = y;
        }
      }
    }
    const cx = (x0 + x1) / 2, cy = (y0 + y1) / 2, r = Math.max(x1 - x0, y1 - y0) / 2 + 2;

    const circulo = (lado) => {
      const c = document.createElement('canvas');
      c.width = c.height = lado;
      const g = c.getContext('2d');
      g.imageSmoothingQuality = 'high';
      g.beginPath();
      g.arc(lado / 2, lado / 2, lado / 2, 0, Math.PI * 2);
      g.clip();
      g.fillStyle = '#ffffff';
      g.fillRect(0, 0, lado, lado);
      g.drawImage(base, cx - r, cy - r, 2 * r, 2 * r, 0, 0, lado, lado);
      return c;
    };
    const datos = (url) => url.split(',')[1];
    return {
      webp: datos(circulo(256).toDataURL('image/webp', 0.9)),
      touch: datos(circulo(180).toDataURL('image/png')),
      ico: [16, 32, 48].map((lado) => ({ lado, png: datos(circulo(lado).toDataURL('image/png')) })),
      caja: { x0, y0, x1, y1 },
    };
  },
  { b64: readFileSync(entrada).toString('base64') },
);
await navegador.close();

writeFileSync('web/images/logo-tree-tops.webp', Buffer.from(salidas.webp, 'base64'));
writeFileSync('web/images/logo-tree-tops-180.png', Buffer.from(salidas.touch, 'base64'));

// .ico con imágenes PNG adentro (lo aceptan todos los navegadores actuales).
const pngs = salidas.ico.map(({ lado, png }) => ({ lado, bytes: Buffer.from(png, 'base64') }));
const cabecera = Buffer.alloc(6 + 16 * pngs.length);
cabecera.writeUInt16LE(0, 0);
cabecera.writeUInt16LE(1, 2);
cabecera.writeUInt16LE(pngs.length, 4);
let desplazamiento = cabecera.length;
pngs.forEach(({ lado, bytes }, i) => {
  const e = 6 + 16 * i;
  cabecera.writeUInt8(lado, e);
  cabecera.writeUInt8(lado, e + 1);
  cabecera.writeUInt16LE(1, e + 4);
  cabecera.writeUInt16LE(32, e + 6);
  cabecera.writeUInt32LE(bytes.length, e + 8);
  cabecera.writeUInt32LE(desplazamiento, e + 12);
  desplazamiento += bytes.length;
});
writeFileSync('web/favicon.ico', Buffer.concat([cabecera, ...pngs.map((p) => p.bytes)]));
console.log('Círculo detectado:', salidas.caja, '→ web/images/logo-tree-tops.webp, -180.png, web/favicon.ico');
