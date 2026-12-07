# Plan 001 – Página de inicio

- **Estado:** Aprobado
- Basado en la estructura que genera `jaspr create --mode static --routing multi-page` (Jaspr 0.23.x).

## Punto de partida (lo que genera Jaspr)

| Archivo generado | Qué hacemos |
|---|---|
| `lib/main.server.dart` | Llama a `configurarDependencias()` antes de `runApp`. Cambia `title` y estilos globales. |
| `lib/app.dart` | Pasa a `lib/app/app.dart`. Router con `/` y `/cabanas`. Se quita `/about`. |
| `lib/components/header.dart` | Pasa a `lib/core/header.dart` (lo comparten todas las páginas). Su rediseño queda para más adelante; los enlaces cambian a Inicio y Cabañas. |
| `lib/pages/home.dart`, `lib/pages/about.dart`, `lib/components/counter.dart` | Se borran (ejemplos de Jaspr). |
| `lib/constants/theme.dart` | Se mueve a `lib/core/theme.dart`. |

## Domain (`lib/features/home/domain/`, Dart puro)

| Tipo | Nombre | Responsabilidad |
|---|---|---|
| Entidad | `ContenidoHome` | `titulo`, `frase`, `presentacion`, `ubicacion`, `imagenPrincipal`, `textoBotonReserva`, `seo` |
| Entidad | `Imagen` | `ruta`, `alt` (valida que `alt` no esté vacío) |
| Entidad | `Seo` | `titulo`, `descripcion` |
| Repositorio (interfaz) | `HomeRepository` | `Future<ContenidoHome> obtenerContenido()` |
| Caso de uso | `ObtenerContenidoHome` | Un único `call()` que delega en el repositorio |

`Imagen` y `Seo` se crean en `home/` y se mueven a `lib/core/` cuando otra feature los necesite.

## Data (`lib/features/home/data/`)

| Tipo | Nombre | Fuente |
|---|---|---|
| Modelo | `ContenidoHomeModel` | `fromJson` → entidad `ContenidoHome` |
| Datasource | `HomeLocalDataSource` | `content/home.json` (lectura con `dart:io` durante el pre-render) |
| Repositorio (impl) | `HomeRepositoryImpl` | Usa el datasource y convierte el modelo en entidad |

Formato de `content/home.json`:

```json
{
  "titulo": "Tree Tops",
  "frase": "PENDIENTE",
  "presentacion": "PENDIENTE",
  "ubicacion": "PENDIENTE",
  "imagenPrincipal": { "ruta": "/images/home-principal-provisional.svg", "alt": "Imagen provisional: la foto principal del lodge está pendiente" },
  "textoBotonReserva": "Reservar",
  "seo": { "titulo": "Tree Tops Lodge – PENDIENTE", "descripcion": "PENDIENTE" }
}
```

## Presentation (`lib/features/home/presentation/`)

| Ruta | Página | Componentes | ¿`@client`? |
|---|---|---|---|
| `/` | `HomePage` (`AsyncStatelessComponent`): llama a `ObtenerContenidoHome` y define `Document.head(title:, meta: {'description': ...})` | `HeroSection(contenido)`: `h1`, frase, `img` con `alt`, enlace a `/cabanas` | No: todo es contenido estático |
| `/cabanas` | `CabanasPage` provisional (`lib/features/cabanas/presentation/pages/`) con un `h1` "Cabañas" | — | No |

`HeroSection` recibe la entidad ya cargada: es un componente puro y se prueba con `testComponents` sin mocks de archivos.

## Inyección de dependencias (`lib/app/di.dart`)

- `HomeLocalDataSource` (lazy singleton)
- `HomeRepository` → `HomeRepositoryImpl` (lazy singleton)
- `ObtenerContenidoHome` (factory)

## Decisiones y alternativas descartadas

- **Leer el contenido en el pre-render con `dart:io`**, en vez de incrustarlo como constante de Dart: la familia edita un JSON sin tocar código. Funciona porque en modo static las páginas sin `@client` solo se ejecutan durante `jaspr build` / `jaspr serve`.
- **Sin `@client` en la home**: el ejemplo de Jaspr la marca como `@client` por el contador; nosotros no tenemos interactividad y así no se envía JavaScript.
- `/cabanas` provisional para que el criterio 4 sea verificable; la página real es la spec 002, que la reemplaza.

## Ajustes durante la implementación
- La imagen principal provisional es un SVG (`web/images/home-principal-provisional.svg`), no `.webp`: es un marcador temporal hasta tener la foto real, que sí irá en `.webp`. Su `alt` describe que es provisional, porque un `alt` "PENDIENTE" no le sirve a un lector de pantalla.
- `ObtenerContenidoHome` devuelve `Future<ContenidoHome>` y no `Result<T>`: se ejecuta solo en el build, y si `content/home.json` falta o está mal formado, **el build debe fallar** (no hay ningún usuario a quien mostrarle el error). `Result<T>` se usa en los casos de uso que corren en el navegador (specs 003–005).

## Riesgos

- Mientras `content/home.json` tenga valores `PENDIENTE`, se puede desplegar en las URLs de vista previa de los PR, pero **no se fusiona a `main`** (producción).
- Si la API de `AsyncStatelessComponent` cambia en Jaspr 0.24, se ajusta con el skill `jaspr-fundamentals`.
