# Despliegue: GitHub + Firebase Hosting

El workflow `.github/workflows/ci.yml` hace lo siguiente:

- **En cada Pull Request:** formato → análisis → `dart test` → `jaspr build` → BDD. Si Firebase está configurado, publica además una **URL de vista previa** temporal y la comenta en el PR.
- **En cada push a `main`:** lo mismo y, si todo pasa, publica en **producción**.

El job `deploy` se queda apagado hasta que configures Firebase. Mientras tanto, el CI solo construye y prueba.

## 1. Repositorio en GitHub

```powershell
.\scripts\setup.ps1 -CrearRepoGitHub
```

Si prefieres hacerlo a mano: crea el repositorio privado en GitHub y luego:

```powershell
git remote add origin https://github.com/<tu-usuario>/tree-tops-web.git
git push -u origin main
```

## 2. Proteger `main`

En GitHub: **Settings → Branches → Add branch ruleset** (o *Add rule*) para `main`:

- Exigir Pull Request antes de hacer merge.
- Exigir que pase el check **build-test**.
- Bloquear el *force push*.

## 3. Firebase Hosting

1. En https://console.firebase.google.com crea un proyecto (por ejemplo `tree-tops-lodge`). Anota su **ID**.
2. En la terminal, dentro de la carpeta del proyecto:
   ```powershell
   npm i -g firebase-tools
   firebase login
   firebase use --add          # elige el proyecto; crea .firebaserc
   firebase init hosting:github
   ```
   En `init hosting:github`:
   - Repositorio: `<tu-usuario>/tree-tops-web`.
   - ¿Ejecutar un build antes de cada deploy? → **No** (el build lo hace nuestro CI).
   - ¿Deploy automático al hacer merge? → **No** (nuestro CI ya lo hace).
   - Al final, la consola muestra el nombre del **secreto** que creó en GitHub, algo como `FIREBASE_SERVICE_ACCOUNT_TREE_TOPS_LODGE`.
3. Ajustes después de `init`:
   - Si creó archivos `.github/workflows/firebase-hosting-*.yml`, **bórralos**. El nuestro es `ci.yml`.
   - Con `git diff firebase.json`, confirma que se conservan `"public": "build/jaspr"` y `"cleanUrls": true`.
   - En `ci.yml`, cambia `secrets.FIREBASE_SERVICE_ACCOUNT` por el nombre del secreto que creó Firebase.
4. En GitHub: **Settings → Secrets and variables → Actions → Variables → New variable**:
   - Nombre: `FIREBASE_PROJECT_ID`
   - Valor: el ID del proyecto de Firebase
5. Agrega también la variable `FIREBASE_API_KEY` con la **clave web** del proyecto (Firebase → Configuración del proyecto → General → *Clave de API web*). No es secreta: viaja al navegador, y la protección real son las reglas de Firestore. Aun así, restríngela a los dominios del sitio en Google Cloud → *APIs y servicios* → *Credenciales*.
6. Haz commit de `.firebaserc` y de los cambios. A partir de ahí, cada PR tendrá su vista previa y cada merge a `main` publicará la web.

## 4. Firestore, Auth y cuentas de la familia (spec 005)

1. En Firebase, activa **Firestore Database** (modo producción) y, en **Authentication → Sign-in method**, el proveedor **Correo electrónico/contraseña**. No actives el registro público desde el sitio: el sitio no tiene formulario de registro.
2. Publica las reglas del repositorio: `firebase deploy --only firestore:rules`.
3. Por cada persona de la familia que use el panel:
   - En **Authentication → Users → Add user**, crea la cuenta con su correo y una **contraseña larga** (12 caracteres o más). Copia el **UID** que aparece en la lista.
   - En **Firestore → Iniciar colección** `admins`, crea un documento cuyo **ID sea ese UID** (sin campos). Solo las cuentas con este documento pueden ver y decidir solicitudes.
4. Para quitar el acceso a alguien: borra su documento de `admins` (y, si quieres, deshabilita la cuenta en Authentication).
5. Si alguien olvida su contraseña, se cambia desde **Authentication → Users** (el sitio no tiene recuperación de contraseña).

## 5. Calendarios de Airbnb (spec 007)

El workflow `.github/workflows/sincronizar-airbnb.yml` corre **cada hora**. Lee el calendario iCal de Airbnb de cada cabaña y marca esas noches como ocupadas en Firestore. También se puede lanzar a mano: **Actions → Sincronizar calendarios de Airbnb → Run workflow**. GitHub solo ejecuta los `schedule` desde `main`, así que empieza a correr cuando el PR se une a `main`.

1. **Enlaces (ya configurados):** los Secrets `AIRBNB_ICAL_CASA_DEL_ARBOL`, `AIRBNB_ICAL_CABANA_ILALO` y `AIRBNB_ICAL_CASA_DE_PIEDRA`. Cada enlace se obtiene en Airbnb → *Calendario* → *Disponibilidad* → *Exportar calendario*. **Son secretos:** quien los tenga ve las fechas y datos parciales de los huéspedes. Nunca van en el código, en `content/` ni en el sitio.
2. **Cuenta de servicio:** el secreto `FIREBASE_SERVICE_ACCOUNT` (el mismo del paso 3) necesita permiso para escribir en Firestore. En Google Cloud → *IAM*, dale a esa cuenta el rol **Usuario de Cloud Datastore** (`roles/datastore.user`).
3. **Variable** `FIREBASE_PROJECT_ID` (paso 3): sin ella, el workflow no corre.

**Si un enlace se filtra:** en Airbnb, *Exportar calendario* → genera un enlace nuevo (el anterior deja de funcionar) y actualiza el Secret:

```powershell
gh secret set AIRBNB_ICAL_CABANA_ILALO   # pega el enlace nuevo cuando lo pida
```

**En local (contra Firebase Emulator):** copia `.env.example` como `.env` (git lo ignora) y pega los enlaces. Con `npm run emulador` corriendo:

```powershell
npm run sync:airbnb:emulador
```

El registro solo muestra la cabaña y cuántas noches se ocuparon o liberaron. Si Airbnb falla para una cabaña, sus noches quedan como estaban y el workflow termina en rojo (GitHub te avisa por correo).

## 6. Dominio propio (opcional)

En Firebase: **Hosting → Add custom domain** y sigue los pasos para añadir los registros DNS en tu proveedor de dominio.
