import { readFileSync } from 'node:fs';
import { createBdd } from 'playwright-bdd';

// Prepara Firebase Emulator antes de cada escenario con la etiqueta @emulador:
// borra todos los datos y carga los datos ficticios de features/datos/.
// "Bearer owner" es una credencial que SOLO acepta el emulador para saltarse
// las reglas al cargar datos de prueba; en producción no existe.

const { Before } = createBdd();

const HOST = process.env.FIRESTORE_EMULATOR_HOST ?? '127.0.0.1:8085';
const datos = JSON.parse(readFileSync('features/datos/ocupacion.json', 'utf-8')) as {
  proyecto: string;
  ocupacion: { cabanaId: string; fecha: string; reservaId: string }[];
};
const BASE = `http://${HOST}/v1/projects/${datos.proyecto}/databases/(default)/documents`;
const CABECERAS = { Authorization: 'Bearer owner', 'Content-Type': 'application/json' };

async function verificar(respuesta: Response, accion: string) {
  if (!respuesta.ok) {
    throw new Error(`Emulador: falló ${accion} (${respuesta.status}): ${await respuesta.text()}`);
  }
}

Before({ tags: '@emulador' }, async () => {
  await verificar(
    await fetch(`http://${HOST}/emulator/v1/projects/${datos.proyecto}/databases/(default)/documents`, {
      method: 'DELETE',
    }),
    'borrar los datos',
  );

  for (const noche of datos.ocupacion) {
    const id = `${noche.cabanaId}_${noche.fecha}`;
    await verificar(
      await fetch(`${BASE}/ocupacion/${id}`, {
        method: 'PATCH',
        headers: CABECERAS,
        body: JSON.stringify({
          fields: {
            cabanaId: { stringValue: noche.cabanaId },
            fecha: { stringValue: noche.fecha },
            reservaId: { stringValue: noche.reservaId },
          },
        }),
      }),
      `cargar ocupacion/${id}`,
    );
  }
});
