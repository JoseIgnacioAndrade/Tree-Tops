// Acceso directo a Firebase Emulator para preparar y comprobar datos en el BDD.
// "Bearer owner" es una credencial que SOLO acepta el emulador para saltarse
// las reglas; en producción no existe.

export const PROYECTO = 'demo-treetops';
const HOST = process.env.FIRESTORE_EMULATOR_HOST ?? '127.0.0.1:8085';
const BASE = `http://${HOST}/v1/projects/${PROYECTO}/databases/(default)/documents`;
const CABECERAS = { Authorization: 'Bearer owner', 'Content-Type': 'application/json' };

async function verificar(respuesta: Response, accion: string) {
  if (!respuesta.ok) {
    throw new Error(`Emulador: falló ${accion} (${respuesta.status}): ${await respuesta.text()}`);
  }
}

/** Borra todos los documentos del emulador. */
export async function borrarTodo() {
  await verificar(
    await fetch(`http://${HOST}/emulator/v1/projects/${PROYECTO}/databases/(default)/documents`, {
      method: 'DELETE',
    }),
    'borrar los datos',
  );
}

/** Marca una noche como ocupada (como lo hará la aprobación de la spec 005). */
export async function ocuparNoche(cabanaId: string, fecha: string, reservaId: string) {
  const id = `${cabanaId}_${fecha}`;
  await verificar(
    await fetch(`${BASE}/ocupacion/${id}`, {
      method: 'PATCH',
      headers: CABECERAS,
      body: JSON.stringify({
        fields: {
          cabanaId: { stringValue: cabanaId },
          fecha: { stringValue: fecha },
          reservaId: { stringValue: reservaId },
        },
      }),
    }),
    `cargar ocupacion/${id}`,
  );
}

type ValorFirestore = { stringValue?: string; integerValue?: string };

/** Lee todas las noches de `ocupacion` (id → campos de texto). */
export async function noches(): Promise<Record<string, Record<string, string | undefined>>> {
  const respuesta = await fetch(`${BASE}/ocupacion?pageSize=1000`, { headers: CABECERAS });
  await verificar(respuesta, 'leer ocupacion');
  const cuerpo = (await respuesta.json()) as { documents?: { name: string; fields: Record<string, ValorFirestore> }[] };
  return Object.fromEntries(
    (cuerpo.documents ?? []).map((documento) => [
      documento.name.split('/').pop()!,
      Object.fromEntries(Object.entries(documento.fields).map(([campo, valor]) => [campo, valor.stringValue])),
    ]),
  );
}

/** Lee todas las solicitudes de reserva como objetos simples (solo texto y enteros). */
export async function solicitudes(): Promise<Record<string, string | number | undefined>[]> {
  const respuesta = await fetch(`${BASE}/reservas?pageSize=300`, { headers: CABECERAS });
  await verificar(respuesta, 'leer reservas');
  const cuerpo = (await respuesta.json()) as {
    documents?: { fields: Record<string, ValorFirestore> }[];
  };
  return (cuerpo.documents ?? []).map((documento) =>
    Object.fromEntries(
      Object.entries(documento.fields).map(([campo, valor]) => [
        campo,
        valor.stringValue ?? (valor.integerValue !== undefined ? Number(valor.integerValue) : undefined),
      ]),
    ),
  );
}

/** "2027-01-20" → "2027-01-21" (fechas sin hora, en UTC para no depender de la zona). */
export function diaSiguiente(iso: string): string {
  const fecha = new Date(`${iso}T00:00:00Z`);
  fecha.setUTCDate(fecha.getUTCDate() + 1);
  return fecha.toISOString().slice(0, 10);
}

// --- Firebase Auth Emulator (spec 005) ---

const HOST_AUTH = process.env.FIREBASE_AUTH_EMULATOR_HOST ?? '127.0.0.1:9099';

/** Borra todas las cuentas del emulador de Auth. */
export async function borrarCuentas() {
  await verificar(
    await fetch(`http://${HOST_AUTH}/emulator/v1/projects/${PROYECTO}/accounts`, { method: 'DELETE' }),
    'borrar las cuentas',
  );
}

/** Crea una cuenta con correo y contraseña; devuelve su uid. */
export async function crearCuenta(correo: string, contrasena: string): Promise<string> {
  const respuesta = await fetch(
    `http://${HOST_AUTH}/identitytoolkit.googleapis.com/v1/accounts:signUp?key=demo-api-key`,
    {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ email: correo, password: contrasena, returnSecureToken: true }),
    },
  );
  await verificar(respuesta, `crear la cuenta ${correo}`);
  return ((await respuesta.json()) as { localId: string }).localId;
}

/** Guarda admins/{uid}: la cuenta pasa a ser de la familia. */
export async function hacerFamilia(uid: string) {
  await verificar(
    await fetch(`${BASE}/admins/${uid}`, { method: 'PATCH', headers: CABECERAS, body: JSON.stringify({ fields: {} }) }),
    `guardar admins/${uid}`,
  );
}

/** Guarda una reserva con los campos tal como los escribe el sitio. */
export async function guardarReserva(id: string, datos: Record<string, string | number>) {
  const fields: Record<string, unknown> = { creadaEn: { timestampValue: '2026-12-01T12:00:00Z' } };
  for (const [campo, valor] of Object.entries(datos)) {
    fields[campo] = typeof valor === 'number' ? { integerValue: String(valor) } : { stringValue: valor };
  }
  await verificar(
    await fetch(`${BASE}/reservas/${id}`, { method: 'PATCH', headers: CABECERAS, body: JSON.stringify({ fields }) }),
    `guardar reservas/${id}`,
  );
}
