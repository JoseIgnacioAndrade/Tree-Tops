# Seguridad – Tree Tops

Qué se protege, cómo se protege y qué riesgos quedan aceptados en el MVP. La regla principal: **la interfaz no protege nada; la protección real está en las reglas de Firestore**, y esas reglas tienen pruebas automáticas.

## 1. Qué se protege

| Activo | Dónde vive | Riesgo si se expone |
|---|---|---|
| Datos de contacto de los huéspedes (nombre, correo, teléfono, mensaje) | `reservas` (Firestore) | Privacidad de terceros |
| Calendario de ocupación | `ocupacion` (Firestore) | Reservas dobles o noches bloqueadas sin razón |
| Cuentas de la familia | Firebase Auth + `admins/{uid}` | Alguien aprueba o rechaza reservas, o lee datos personales |
| Contenido del sitio | `content/`, en el repositorio | Se cambia solo por Pull Request con el CI en verde |
| **URLs secretas del calendario de Airbnb** (una por cabaña, spec 007) | GitHub **Secrets** (`AIRBNB_ICAL_*`) y el `.env` local (ignorado por git) | Cualquiera con el enlace ve las fechas ocupadas de la cabaña |
| Cuenta de servicio de Firebase (sincronización con Airbnb y despliegue) | GitHub **Secrets** (`FIREBASE_SERVICE_ACCOUNT`) | Escritura total en Firestore, saltando las reglas |
| Dirección de la familia | No se publica | El sitio muestra solo el sector (Alangasí) y un enlace de búsqueda al mapa (spec 010) |

## 2. Quién puede hacer qué

Implementado en [`firestore.rules`](../firestore.rules) y probado en [`firestore-tests/reglas.test.mjs`](../firestore-tests/reglas.test.mjs) (`npm run reglas`, 41 pruebas, se corren en el CI).

| Colección | Visitante (sin sesión) | Cuenta sin acceso | Familia (`admins/{uid}` existe) |
|---|---|---|---|
| `reservas` | **solo crear** una solicitud válida | igual que el visitante | leer y listar; cambiar **solo** `estado` (de pendiente a aprobada o rechazada) y `decididaEn` |
| `ocupacion` | leer de a un documento (`get`, sin listar) | igual | crear, **solo** en el mismo commit que aprueba su reserva (`getAfter`), dentro de su rango y de su cabaña |
| `admins` | — | leer **su propio** documento (para saber que no tiene acceso) | leer su propio documento |

Nadie puede, ni siquiera la familia desde el sitio: borrar o cambiar noches ocupadas, escribir en `admins`, cambiar los datos de una solicitud o decidir una que ya no está pendiente.

**Validación de una solicitud nueva** (además de la del dominio, en `ValidarSolicitud`):
- exactamente los campos permitidos;
- `estado == 'pendiente'`;
- `creadaEn` igual a la hora del servidor;
- fechas `AAAA-MM-DD` con al menos 5 noches;
- de 1 a 20 huéspedes (entero);
- nombre de 1 a 80 caracteres, correo ≤ 120, teléfono ≤ 20 (al menos uno de los dos) y mensaje ≤ 500.

## 3. Medidas por tipo de amenaza

| Amenaza | Medida |
|---|---|
| **Overbooking** (dos reservas en la misma noche) | Cada noche es un documento `ocupacion/{cabanaId}_{fecha}`; aprobar es **un commit atómico** con la precondición `exists=false`. Si una noche ya existe, no se aplica nada. |
| **Doble envío** del formulario | Id de solicitud generado en el navegador con `Random.secure()` + precondición `exists=false`: un reintento nunca crea una segunda solicitud. Además, el botón se desactiva mientras envía. |
| **Manipular datos desde un script** (estado "aprobada", campos extra, fecha falsa) | Reglas de Firestore (sección 2), probadas con intentos maliciosos. |
| **Inyección de HTML / XSS** con el nombre o el mensaje del huésped | Todo texto se dibuja con `Component.text` (Jaspr lo escapa). Hay un test con `<script>` en el mensaje (`panel_familia_view_test.dart`). No se usa HTML crudo. |
| **Robo de sesión** del panel | El `idToken` vive **solo en memoria** (no `localStorage` ni cookies). Al recargar hay que volver a entrar. |
| **Enumeración de cuentas** | Todos los errores de credenciales muestran el mismo mensaje: "Correo o contraseña incorrectos". |
| **Fuerza bruta** en el inicio de sesión | Firebase Auth limita los intentos (`TOO_MANY_ATTEMPTS_TRY_LATER`), y el panel muestra un aviso propio. |
| **Indexación** de páginas privadas o de flujo | `/panel` tiene `noindex, nofollow` y `/reservar` tiene `noindex`. El panel no aparece en el menú. |
| **Datos reales en pruebas** | Solo datos ficticios (`@ejemplo.test`) en Firebase Emulator (proyecto `demo-treetops`, que no existe en la nube). |
| **Filtración de las URLs iCal de Airbnb** (spec 007) | Viven solo en GitHub Secrets y en `.env` (en `.gitignore`). Las lee `bin/sincronizar_airbnb.dart` en GitHub Actions, que escribe en Firestore solo las **noches ocupadas** (`origen: 'airbnb'`), nunca el enlace. Los mensajes de error no incluyen la URL. Un escenario BDD comprueba que **ningún archivo del sitio construido** contiene `airbnb.com/calendar/ical`. Se revisó el historial de git completo: ninguna URL iCal. |
| **El agente de IA lee o publica secretos** | Hook `proteger.mjs` ([hooks.md](hooks.md)): bloquea leer o copiar `.env`, el push directo a `main`, el force push y los borrados recursivos antes de que el comando se ejecute. |
| **Enlaces externos** (Airbnb, Google Maps) | Abren en pestaña nueva con `rel="noopener noreferrer"`: la página de destino no puede controlar la del sitio ni recibe la URL de origen. Los enlaces públicos de las habitaciones de Airbnb no tienen parámetros de seguimiento (spec 008). |
| **Secretos en el repositorio** | No hay. La clave web de Firebase **no es secreta** (viaja al navegador) y va en `vars` de GitHub. La cuenta de servicio del despliegue va en `secrets`. Las contraseñas de `features/datos/panel.json` solo existen en el emulador. |

## 4. Dependencias

- `npm audit` se revisa al agregar dependencias de Node.
- **`@grpc/grpc-js`:** `firebase` 13 (solo para probar las reglas) traía la 1.9.x, con una vulnerabilidad **alta** (GHSA-m9gg-hp2v-232j). Se fuerza la 1.14.7 con `overrides` en `package.json`.
- **`tar` (riesgo aceptado):** vulnerabilidad alta en `tar`, que trae `firebase-tools` (herramienta de desarrollo: emulador y despliegue). Las correcciones están en `tar` 8.x, pero `firebase-tools` 15.38.1 exige `tar ^7.5.21`; `npm audit fix --force` "lo resolvería" bajando a `firebase-tools` 13, que es peor. **No llega al sitio publicado:** solo se usa en el equipo de desarrollo y en el CI, y no se procesan archivos `.tar` de terceros. Se revisará al actualizar `firebase-tools`.
- **Estado al 2026-12-07:** `npm audit` informa 14 avisos (13 moderados y 1 alto: el de `tar`). Todos vienen de `firebase-tools` (`@google-cloud/pubsub`, `archiver`, `glob`, `minimatch`, `uuid`…). `npm audit fix --force` bajaría `firebase-tools` de versión mayor, así que se aceptan con el mismo argumento que `tar`: son **dependencias de desarrollo** (emulador, pruebas de reglas, despliegue) y **ninguna llega al sitio publicado**, que es HTML, CSS y JavaScript compilado desde Dart, sin paquetes de npm. Se revisan al actualizar `firebase-tools`.
- Las dependencias de Dart están fijadas por `pubspec.lock`. `dart pub outdated` no muestra paquetes descontinuados; las versiones nuevas son menores y de herramientas (`dart_style`, `test_core`). `googleapis_auth` (sincronización con Airbnb) es el paquete oficial de Google en pub.dev.

## 5. Límites conocidos (riesgos aceptados en el MVP)

1. **Spam de solicitudes:** sin App Check ni CAPTCHA, un script puede crear solicitudes **válidas**. Mitigación: las reglas limitan el formato y el tamaño, y la familia rechaza desde el panel. Mejora futura: Firebase App Check.
2. **Formato del correo y capacidad de la cabaña:** el dominio los valida, pero las reglas solo limitan el tamaño del correo y aplican un tope general de 20 huéspedes. Las reglas no conocen las cabañas, porque viven en `content/`.
3. **Reintento después de perder una respuesta:** si se pierde la respuesta del primer envío y el huésped reintenta, producción podría responder `403` en lugar de "ya existe". El huésped vería "No pudimos enviar…" aunque la solicitud sí llegó. Solo ocurre en ese caso y no se puede reproducir en el emulador.
4. **Sesión de una hora:** el token no se renueva; después de una hora el panel pide volver a entrar.
5. **Contraseñas de la familia:** la seguridad del panel depende de ellas. Recomendación: 12 caracteres o más, únicas y guardadas en un gestor de contraseñas. La autenticación en dos pasos queda fuera del MVP.
6. **La lectura de la disponibilidad es pública:** `ocupacion` no tiene datos personales (solo cabaña, fecha e id de la reserva), así que se acepta.
7. **Cancelar una reserva aprobada** no se puede desde el sitio: se hace en la consola de Firebase (spec 005, fuera de alcance).

## 6. Checklist antes de publicar

- [ ] Reglas desplegadas: `firebase deploy --only firestore:rules`.
- [ ] Proveedor de correo y contraseña activo **sin** registro público; cuentas de la familia con contraseñas largas y su documento `admins/{uid}` ([despliegue.md](despliegue.md)).
- [ ] Clave web de Firebase restringida a los dominios del sitio (Google Cloud → Credenciales).
- [x] `main` protegida: PR obligatorio, check `build-test` en verde, sin force push y también para administradores.
- [ ] Secrets de la sincronización con Airbnb cargados en GitHub (`FIREBASE_SERVICE_ACCOUNT`, `AIRBNB_ICAL_*`) y variable `FIREBASE_PROJECT_ID` ([despliegue.md](despliegue.md) §5).
- [ ] Sin `PENDIENTE` en `content/`: solo falta la frase del lodge (`content/home.json`).
- [ ] Texto definitivo del aviso de privacidad del formulario (hoy es provisional, spec 004).
