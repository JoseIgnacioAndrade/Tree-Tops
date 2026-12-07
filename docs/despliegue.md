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
5. Haz commit de `.firebaserc` y de los cambios. A partir de ahí, cada PR tendrá su vista previa y cada merge a `main` publicará la web.

## 4. Dominio propio (opcional)

En Firebase: **Hosting → Add custom domain** y sigue los pasos para añadir los registros DNS en tu proveedor de dominio.
