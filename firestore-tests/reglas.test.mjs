// Pruebas de las reglas de Firestore (firestore.rules) contra Firebase Emulator.
//
// El BDD prueba lo que hace la interfaz; estas pruebas prueban lo que un
// visitante malicioso podría intentar con un script, que la interfaz nunca hace.
// Ejecutar con: npm run reglas
import { readFileSync } from 'node:fs';
import { after, afterEach, before, describe, test } from 'node:test';
import {
  assertFails,
  assertSucceeds,
  initializeTestEnvironment,
} from '@firebase/rules-unit-testing';
import {
  Timestamp,
  collection,
  deleteDoc,
  doc,
  getDoc,
  getDocs,
  query,
  serverTimestamp,
  setDoc,
  updateDoc,
  where,
  writeBatch,
} from 'firebase/firestore';

const [host, puerto] = (process.env.FIRESTORE_EMULATOR_HOST ?? '127.0.0.1:8085').split(':');

/** @type {import('@firebase/rules-unit-testing').RulesTestEnvironment} */
let entorno;

before(async () => {
  entorno = await initializeTestEnvironment({
    projectId: 'demo-treetops',
    firestore: { rules: readFileSync('firestore.rules', 'utf8'), host, port: Number(puerto) },
  });
});

afterEach(() => entorno.clearFirestore());
after(() => entorno.cleanup());

/** Base de datos de un visitante sin sesión. */
const visitante = () => entorno.unauthenticatedContext().firestore();

/** Solicitud válida con datos ficticios; [cambios] reemplaza campos. */
function solicitud(cambios = {}) {
  return {
    cabanaId: 'casa-del-arbol',
    llegada: '2027-01-20',
    salida: '2027-01-25',
    huespedes: 2,
    nombre: 'Huésped Ficticio',
    correo: 'huesped@ejemplo.test',
    telefono: '',
    mensaje: '',
    estado: 'pendiente',
    creadaEn: serverTimestamp(),
    ...cambios,
  };
}

const crear = (datos, id = 'solicitud-1') => setDoc(doc(visitante(), 'reservas', id), datos);

/** Guarda una solicitud saltándose las reglas (como lo haría el panel). */
async function existente(id = 'solicitud-1') {
  await entorno.withSecurityRulesDisabled((ctx) =>
    setDoc(doc(ctx.firestore(), 'reservas', id), solicitud()),
  );
}

describe('reservas: un visitante puede crear una solicitud válida', () => {
  test('con correo', () => assertSucceeds(crear(solicitud())));

  test('solo con teléfono', () =>
    assertSucceeds(crear(solicitud({ correo: '', telefono: '+593 99 000 0000' }))));

  test('con 5 noches que cruzan de mes', () =>
    assertSucceeds(crear(solicitud({ llegada: '2027-01-30', salida: '2027-02-04' }))));

  test('con más de 5 noches y un mensaje', () =>
    assertSucceeds(crear(solicitud({ salida: '2027-02-10', mensaje: 'Llegamos tarde.' }))));
});

describe('reservas: un visitante NO puede', () => {
  test('leer una solicitud', async () => {
    await existente();
    await assertFails(getDoc(doc(visitante(), 'reservas', 'solicitud-1')));
  });

  test('listar las solicitudes', () => assertFails(getDocs(collection(visitante(), 'reservas'))));

  test('actualizar una solicitud', async () => {
    await existente();
    await assertFails(updateDoc(doc(visitante(), 'reservas', 'solicitud-1'), { estado: 'aprobada' }));
  });

  test('borrar una solicitud', async () => {
    await existente();
    await assertFails(deleteDoc(doc(visitante(), 'reservas', 'solicitud-1')));
  });

  test('crearla con un estado distinto de pendiente', () =>
    assertFails(crear(solicitud({ estado: 'aprobada' }))));

  test('agregar campos extra', () => assertFails(crear(solicitud({ precio: 0 }))));

  test('omitir un campo', () => {
    const { mensaje: _, ...sinMensaje } = solicitud();
    return assertFails(crear(sinMensaje));
  });

  test('poner su propia fecha de creación', () =>
    assertFails(crear(solicitud({ creadaEn: Timestamp.fromDate(new Date('2020-01-01')) }))));

  test('usar una cabaña con id inválido', () =>
    assertFails(crear(solicitud({ cabanaId: '../ocupacion' }))));

  test('pedir menos de 5 noches', () => assertFails(crear(solicitud({ salida: '2027-01-23' }))));

  test('pedir una salida anterior a la llegada', () =>
    assertFails(crear(solicitud({ llegada: '2027-01-25', salida: '2027-01-20' }))));

  test('usar fechas mal escritas', async () => {
    await assertFails(crear(solicitud({ llegada: '20/01/2027' })));
    await assertFails(crear(solicitud({ salida: 20270125 })));
  });

  test('pedir 0 o más de 20 huéspedes, o un número que no es entero', async () => {
    await assertFails(crear(solicitud({ huespedes: 0 })));
    await assertFails(crear(solicitud({ huespedes: 21 })));
    await assertFails(crear(solicitud({ huespedes: 2.5 })));
    await assertFails(crear(solicitud({ huespedes: '2' })));
  });

  test('dejar el nombre vacío o pasarse de 80 caracteres', async () => {
    await assertFails(crear(solicitud({ nombre: '' })));
    await assertFails(crear(solicitud({ nombre: 'a'.repeat(81) })));
  });

  test('enviarla sin correo ni teléfono', () =>
    assertFails(crear(solicitud({ correo: '', telefono: '' }))));

  test('pasarse de los límites de correo, teléfono o mensaje', async () => {
    await assertFails(crear(solicitud({ correo: `${'a'.repeat(115)}@x.test` })));
    await assertFails(crear(solicitud({ telefono: '1'.repeat(21) })));
    await assertFails(crear(solicitud({ mensaje: 'a'.repeat(501) })));
  });
});

describe('ocupacion', () => {
  test('un visitante puede leer una noche', () =>
    assertSucceeds(getDoc(doc(visitante(), 'ocupacion', 'casa-del-arbol_2027-01-10'))));

  test('un visitante no puede listar ni escribir noches', async () => {
    await assertFails(getDocs(collection(visitante(), 'ocupacion')));
    await assertFails(
      setDoc(doc(visitante(), 'ocupacion', 'casa-del-arbol_2027-01-20'), { fecha: '2027-01-20' }),
    );
  });
});

// ---------------------------------------------------------------------------
// Panel de la familia (spec 005)
// ---------------------------------------------------------------------------

const UID_FAMILIA = 'uid-familia-ficticia';
const UID_SIN_ACCESO = 'uid-sin-acceso-ficticia';

const familia = () => entorno.authenticatedContext(UID_FAMILIA).firestore();
const sinAcceso = () => entorno.authenticatedContext(UID_SIN_ACCESO).firestore();

/** Solicitud ya guardada (fechas de la Casa de Piedra: 5 noches de febrero). */
const PENDIENTE = {
  cabanaId: 'casa-de-piedra',
  llegada: '2027-02-01',
  salida: '2027-02-06',
  huespedes: 2,
  nombre: 'Huésped Uno',
  correo: 'uno@ejemplo.test',
  telefono: '',
  mensaje: '',
  estado: 'pendiente',
  creadaEn: Timestamp.fromDate(new Date('2026-12-01T12:00:00Z')),
};

const NOCHES = ['2027-02-01', '2027-02-02', '2027-02-03', '2027-02-04', '2027-02-05'];

/** Prepara la base sin reglas: la cuenta de la familia en admins/ y solicitudes. */
async function preparar({ reservas = { r1: PENDIENTE }, ocupacion = {} } = {}) {
  await entorno.withSecurityRulesDisabled(async (ctx) => {
    const db = ctx.firestore();
    await setDoc(doc(db, 'admins', UID_FAMILIA), {});
    for (const [id, datos] of Object.entries(reservas)) await setDoc(doc(db, 'reservas', id), datos);
    for (const [id, datos] of Object.entries(ocupacion)) await setDoc(doc(db, 'ocupacion', id), datos);
  });
}

const noche = (fecha, cambios = {}) => ({ cabanaId: 'casa-de-piedra', fecha, reservaId: 'r1', ...cambios });

/** Lote de aprobación: la reserva pasa a aprobada y se crea una noche por fecha. */
function aprobar(db, { noches = NOCHES, reserva = 'r1', datosNoche = noche, idNoche } = {}) {
  const lote = writeBatch(db);
  lote.update(doc(db, 'reservas', reserva), { estado: 'aprobada', decididaEn: serverTimestamp() });
  for (const fecha of noches) {
    const datos = datosNoche(fecha);
    lote.set(doc(db, 'ocupacion', idNoche?.(fecha) ?? `${datos.cabanaId}_${fecha}`), datos);
  }
  return lote.commit();
}

const pendientes = (db) => getDocs(query(collection(db, 'reservas'), where('estado', '==', 'pendiente')));

describe('panel: la familia puede', () => {
  test('leer y listar las solicitudes', async () => {
    await preparar();
    await assertSucceeds(getDoc(doc(familia(), 'reservas', 'r1')));
    await assertSucceeds(pendientes(familia()));
  });

  test('aprobar una solicitud ocupando sus noches en un solo lote', async () => {
    await preparar();
    await assertSucceeds(aprobar(familia()));
  });

  test('rechazar una solicitud', async () => {
    await preparar();
    await assertSucceeds(
      updateDoc(doc(familia(), 'reservas', 'r1'), { estado: 'rechazada', decididaEn: serverTimestamp() }),
    );
  });

  test('leer su propio documento de admins', async () => {
    await preparar();
    await assertSucceeds(getDoc(doc(familia(), 'admins', UID_FAMILIA)));
  });
});

describe('panel: la familia NO puede', () => {
  test('cambiar otros datos de la solicitud', async () => {
    await preparar();
    await assertFails(
      updateDoc(doc(familia(), 'reservas', 'r1'), {
        estado: 'rechazada',
        decididaEn: serverTimestamp(),
        nombre: 'Otro',
      }),
    );
    await assertFails(updateDoc(doc(familia(), 'reservas', 'r1'), { salida: '2027-02-20' }));
  });

  test('usar un estado inválido o poner su propia fecha de decisión', async () => {
    await preparar();
    const ref = doc(familia(), 'reservas', 'r1');
    await assertFails(updateDoc(ref, { estado: 'cancelada', decididaEn: serverTimestamp() }));
    await assertFails(updateDoc(ref, { estado: 'pendiente', decididaEn: serverTimestamp() }));
    await assertFails(updateDoc(ref, { estado: 'rechazada', decididaEn: Timestamp.fromDate(new Date('2020-01-01')) }));
  });

  test('decidir una solicitud que ya no está pendiente', async () => {
    await preparar({ reservas: { r1: { ...PENDIENTE, estado: 'aprobada' } } });
    await assertFails(
      updateDoc(doc(familia(), 'reservas', 'r1'), { estado: 'rechazada', decididaEn: serverTimestamp() }),
    );
  });

  test('ocupar noches sin aprobar la reserva en el mismo lote', async () => {
    await preparar();
    await assertFails(setDoc(doc(familia(), 'ocupacion', 'casa-de-piedra_2027-02-01'), noche('2027-02-01')));
  });

  test('ocupar una noche fuera del rango, de otra cabaña o con datos mal formados', async () => {
    await preparar();
    // La noche de salida no se ocupa.
    await assertFails(aprobar(familia(), { noches: [...NOCHES, '2027-02-06'] }));
    await assertFails(aprobar(familia(), { noches: ['2027-01-31'] }));
    await assertFails(aprobar(familia(), { datosNoche: (f) => noche(f, { cabanaId: 'casa-del-arbol' }) }));
    await assertFails(aprobar(familia(), { idNoche: (f) => `otra-cabana_${f}` }));
    await assertFails(aprobar(familia(), { datosNoche: (f) => noche(f, { extra: true }) }));
  });

  test('ocupar una noche que ya está ocupada', async () => {
    await preparar({ ocupacion: { 'casa-de-piedra_2027-02-03': noche('2027-02-03', { reservaId: 'otra' }) } });
    await assertFails(aprobar(familia()));
  });

  test('borrar o cambiar una noche ocupada', async () => {
    await preparar({ ocupacion: { 'casa-de-piedra_2027-02-03': noche('2027-02-03') } });
    await assertFails(deleteDoc(doc(familia(), 'ocupacion', 'casa-de-piedra_2027-02-03')));
    await assertFails(updateDoc(doc(familia(), 'ocupacion', 'casa-de-piedra_2027-02-03'), { reservaId: 'x' }));
  });

  test('escribir en admins', async () => {
    await preparar();
    await assertFails(setDoc(doc(familia(), 'admins', UID_SIN_ACCESO), {}));
  });
});

describe('panel: una cuenta sin acceso (o un visitante) NO puede', () => {
  test('leer ni listar solicitudes', async () => {
    await preparar();
    await assertFails(getDoc(doc(sinAcceso(), 'reservas', 'r1')));
    await assertFails(pendientes(sinAcceso()));
    await assertFails(pendientes(visitante()));
  });

  test('aprobar ni rechazar', async () => {
    await preparar();
    await assertFails(aprobar(sinAcceso()));
    await assertFails(
      updateDoc(doc(sinAcceso(), 'reservas', 'r1'), { estado: 'rechazada', decididaEn: serverTimestamp() }),
    );
    await assertFails(aprobar(visitante()));
  });

  test('leer el documento de admins de otra cuenta', async () => {
    await preparar();
    await assertFails(getDoc(doc(sinAcceso(), 'admins', UID_FAMILIA)));
    await assertFails(getDoc(doc(visitante(), 'admins', UID_FAMILIA)));
  });

  test('pero sí puede consultar su propio documento de admins (y no existe)', async () => {
    await preparar();
    const propio = await assertSucceeds(getDoc(doc(sinAcceso(), 'admins', UID_SIN_ACCESO)));
    if (propio.exists()) throw new Error('la cuenta sin acceso no debería estar en admins');
  });
});

// ---------------------------------------------------------------------------
// Spec 007: noches que vienen de Airbnb. Solo las escribe el sincronizador con
// una cuenta de servicio (que no pasa por estas reglas); nadie desde el sitio.
// ---------------------------------------------------------------------------

describe('ocupacion de Airbnb: nadie desde el sitio puede', () => {
  const ID = 'cabana-ilalo_2027-01-20';
  const DE_AIRBNB = { cabanaId: 'cabana-ilalo', fecha: '2027-01-20', origen: 'airbnb' };

  test('crear una noche de Airbnb (ni visitante, ni cuenta sin acceso, ni la familia)', async () => {
    await preparar();
    for (const db of [visitante(), sinAcceso(), familia()]) {
      await assertFails(setDoc(doc(db, 'ocupacion', ID), DE_AIRBNB));
    }
  });

  test('borrar o cambiar una noche de Airbnb', async () => {
    await preparar({ ocupacion: { [ID]: DE_AIRBNB } });
    for (const db of [visitante(), sinAcceso(), familia()]) {
      await assertFails(deleteDoc(doc(db, 'ocupacion', ID)));
      await assertFails(updateDoc(doc(db, 'ocupacion', ID), { fecha: '2027-01-21' }));
    }
  });

  test('pero un visitante sí puede leerla (el calendario público la muestra)', async () => {
    await preparar({ ocupacion: { [ID]: DE_AIRBNB } });
    await assertSucceeds(getDoc(doc(visitante(), 'ocupacion', ID)));
  });
});
