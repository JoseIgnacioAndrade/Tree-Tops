import { readFileSync } from 'node:fs';
import { createBdd } from 'playwright-bdd';
import { borrarTodo, ocuparNoche } from '../soporte/emulador';

// Prepara Firebase Emulator antes de cada escenario con la etiqueta @emulador:
// borra todos los datos y carga los datos ficticios de features/datos/.

const { Before } = createBdd();

const datos = JSON.parse(readFileSync('features/datos/ocupacion.json', 'utf-8')) as {
  ocupacion: { cabanaId: string; fecha: string; reservaId: string }[];
};

Before({ tags: '@emulador' }, async () => {
  await borrarTodo();
  for (const noche of datos.ocupacion) {
    await ocuparNoche(noche.cabanaId, noche.fecha, noche.reservaId);
  }
});
