# Investigación: probar reglas de seguridad y evitar el *overbooking* sin backend

**Pregunta:** ¿cómo se garantiza, en un sitio estático sin servidor propio, que (1) nadie pueda leer ni manipular datos ajenos y (2) dos reservas nunca ocupen la misma noche? ¿Y cómo se **prueba** eso automáticamente, sin tocar datos reales?

**Respuesta corta:** con **reglas de seguridad de Firestore** como única barrera real, **commits atómicos con precondiciones** para la ocupación y **Firebase Emulator** para probar ambas cosas en el CI, con datos ficticios.

## 1. Contexto

El sitio es HTML estático (Jaspr) con islas `@client` que hablan directamente con Firestore y Firebase Auth por REST (arquitectura, decisión 2). No hay un servidor nuestro que valide, así que cualquiera puede llamar a la API de Firestore con un script y saltarse la interfaz. Por eso:

- validar en la interfaz (o en el dominio Dart) sirve para la **experiencia de uso**, pero **no** es una barrera de seguridad;
- la barrera es lo que Firestore acepta o rechaza: sus **reglas** (`firestore.rules`).

Cloud Functions (un backend administrado) habría resuelto esto con código de servidor, pero necesita el plan de pago de Firebase. El MVP usa el plan gratuito (Spark).

## 2. Opciones consideradas

| Opción | A favor | En contra | Decisión |
|---|---|---|---|
| Validar solo en la interfaz | Simple | Cualquier script la salta | Descartada |
| Cloud Functions como API | Lógica en el servidor, en un lenguaje normal | Plan de pago, otro despliegue, más código | Descartada para el MVP |
| **Reglas de Firestore + commits atómicos** | Gratis, sin servidor, la base de datos hace cumplir las reglas | El lenguaje de reglas es limitado (sin bucles, pocas funciones) | **Elegida** |
| Probar las reglas "a mano" en la consola | Nada que instalar | No es repetible ni entra en el CI | Descartada |
| **Firebase Emulator + `@firebase/rules-unit-testing`** | Repetible, local, en el CI, con datos ficticios | Requiere Java y agrega dependencias de Node | **Elegida** |

## 3. Técnicas aplicadas

### 3.1 Una noche = un documento, y crear con precondición

Cada noche ocupada es `ocupacion/{cabanaId}_{AAAA-MM-DD}`. Aprobar una reserva es **un solo `documents:commit`** con:

1. el cambio de estado de la reserva (`updateMask` `[estado, decididaEn]`), y
2. una escritura por noche con `currentDocument.exists = false`.

Un `commit` es atómico: si **una** precondición falla, no se aplica **ninguna** escritura. Así, dos aprobaciones que se solapan no pueden tener éxito las dos, sin bloqueos ni transacciones del lado del cliente.

**Comprobado en el emulador** (spec 004): repetir un `commit` con `exists=false` sobre el mismo id devuelve `409 ALREADY_EXISTS`. El mismo mecanismo hace **idempotente** el envío de una solicitud: el id se genera en el navegador, así que un doble clic o un reintento no la duplica.

### 3.2 `getAfter`: validar el estado *después* del commit

La regla que permite crear una noche no solo pregunta "¿es de la familia?", sino también:

```text
getAfter(/databases/$(database)/documents/reservas/$(n.reservaId)).data.estado == 'aprobada'
&& reserva.cabanaId == n.cabanaId && n.fecha >= reserva.llegada && n.fecha < reserva.salida
```

`getAfter` lee cómo quedará la reserva **al terminar** el commit. Con esto, una noche solo puede ocuparse **en el mismo commit que aprueba su reserva**, y dentro de su rango. Ni una cuenta de la familia comprometida ni un error de la interfaz pueden bloquear noches sueltas.

Las fechas se guardan como texto `AAAA-MM-DD`, que se puede comparar como texto (`>=`, `<`) y además evita errores de zona horaria (Ecuador es UTC−5).

### 3.3 Cambios acotados con `diff().affectedKeys()`

Para que la familia solo pueda **decidir** (y no editar los datos del huésped):

```text
despues.diff(antes).affectedKeys().hasOnly(['estado', 'decididaEn'])
&& antes.estado == 'pendiente' && despues.estado in ['aprobada', 'rechazada']
&& despues.decididaEn == request.time
```

`request.time` obliga a que la fecha la ponga el servidor (`REQUEST_TIME`), no el navegador.

### 3.4 Fechas: diferencia de días dentro de las reglas

Para exigir al menos 5 noches, las reglas convierten el texto en una fecha:

```text
timestamp.date(int(partes[0]), int(partes[1]), int(partes[2]))
```

donde `partes = texto.split('-')`, y comparan `salida >= llegada + duration.value(5, 'd')`.

## 4. Cómo se prueba

- **Reglas, de forma aislada:** `firestore-tests/reglas.test.mjs` usa `@firebase/rules-unit-testing` 6.0.0 con `node --test` contra el emulador. Cada prueba crea un contexto:
  - `unauthenticatedContext()` para el visitante;
  - `authenticatedContext(uid)` para la cuenta sin acceso y para la familia;
  - y prepara los datos con `withSecurityRulesDisabled`.

  Hay **38 pruebas**: lo permitido (`assertSucceeds`) y, sobre todo, los **intentos maliciosos** que la interfaz nunca hace (`assertFails`): estado falso, campos extra, fecha propia, 3 noches, noches fuera de rango, sobrescribir una noche, leer `admins` ajenos…
- **De punta a punta:** los escenarios BDD (Playwright) corren contra el mismo emulador, con cuentas ficticias en el emulador de Auth (`features/datos/panel.json`).
- **En el CI:** `npm run reglas` y `npm run bdd:emulador` corren en GitHub Actions, que necesita Java para el emulador.

El proyecto del emulador es `demo-treetops`. Los proyectos que empiezan con `demo-` no existen en la nube, así que es imposible escribir en producción por error.

## 5. Hallazgos y límites

1. **El orden entre reglas y precondiciones no está garantizado en producción.** En el emulador, la precondición falla primero (`409`). En producción, una escritura sobre una noche que ya existe es un `update`, y las reglas podrían rechazarla antes (`403`). Por eso `AprobarSolicitud` revisa las noches ante un error inesperado y el panel muestra igual el conflicto (spec 005).
2. **Las reglas no ven `content/`:** no conocen la capacidad de cada cabaña. Aplican un tope general (20 huéspedes) y el dominio aplica la capacidad real.
3. **Sin App Check, cualquiera puede crear solicitudes válidas** (spam). Las reglas solo limitan el formato y el tamaño.
4. **Una dependencia de las pruebas traía una vulnerabilidad:** `firebase` 13 traía `@grpc/grpc-js` 1.9 (vulnerabilidad alta). Se forzó la versión 1.14.7 (ver [seguridad.md](seguridad.md)).

## 6. Conclusión

Para un sitio estático, **reglas + precondiciones atómicas** dan garantías equivalentes a un backend pequeño para este caso (crear solicitudes, decidirlas, ocupar noches) y no cuestan nada. Lo que las hace confiables es **probarlas como código**, con casos negativos, en el CI. El costo es aprender un lenguaje de reglas limitado y aceptar unos pocos límites documentados.

## Referencias

- Documentación de Firebase: reglas de seguridad de Cloud Firestore (`getAfter`, `diff`, `request.time`), API REST de Firestore v1 (`documents:commit`, `currentDocument`), Firebase Local Emulator Suite y `@firebase/rules-unit-testing`.
- Código del proyecto: [`firestore.rules`](../firestore.rules), [`firestore-tests/reglas.test.mjs`](../firestore-tests/reglas.test.mjs), `lib/core/data/firestore_rest_client.dart`.
- Specs: [004 – Reserva](../specs/004-reserva/plan.md), [005 – Panel](../specs/005-panel/plan.md).
