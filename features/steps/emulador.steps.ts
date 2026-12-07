import { readFileSync } from 'node:fs';
import { createBdd } from 'playwright-bdd';
import { borrarCuentas, borrarTodo, crearCuenta, guardarReserva, hacerFamilia, ocuparNoche } from '../soporte/emulador';

// Prepara Firebase Emulator antes de cada escenario con la etiqueta @emulador:
// borra todos los datos y carga los datos ficticios de features/datos/.
// Los escenarios @panel además reciben las cuentas de Auth y las solicitudes.

const { Before } = createBdd();

const datos = JSON.parse(readFileSync('features/datos/ocupacion.json', 'utf-8')) as {
  ocupacion: { cabanaId: string; fecha: string; reservaId: string }[];
};

const panel = JSON.parse(readFileSync('features/datos/panel.json', 'utf-8')) as {
  cuentas: { correo: string; contrasena: string; familia: boolean }[];
  reservas: ({ id: string } & Record<string, string | number>)[];
};

Before({ tags: '@emulador' }, async ({ $tags }) => {
  await borrarTodo();
  for (const noche of datos.ocupacion) {
    await ocuparNoche(noche.cabanaId, noche.fecha, noche.reservaId);
  }

  if (!$tags.includes('@panel')) return;
  await borrarCuentas();
  for (const cuenta of panel.cuentas) {
    const uid = await crearCuenta(cuenta.correo, cuenta.contrasena);
    if (cuenta.familia) await hacerFamilia(uid);
  }
  for (const { id, ...reserva } of panel.reservas) {
    await guardarReserva(id, reserva);
  }
});
