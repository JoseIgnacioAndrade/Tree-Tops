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
