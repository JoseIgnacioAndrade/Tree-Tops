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
  deleteDoc,
  doc,
  getDoc,
  getDocs,
  collection,
  serverTimestamp,
  setDoc,
  updateDoc,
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
