# Plan 002 – Catálogo y detalle de las cabañas

- **Estado:** Aprobado
- Parte de lo construido en la spec 001: `lib/core/header.dart`, el router en `lib/app/app.dart` y la página provisional `/cabanas`.

## Restricción de Jaspr que condiciona el diseño

En modo static, **jaspr_router no admite rutas con parámetros** (`/cabanas/:id`). Así lo exige un `assert` en `jaspr_router 0.9.0`, en `platform_server.dart`: *"Routes with path parameters are not supported when using static-site generation"*. Por eso:

- `main.server.dart` carga el catálogo **antes** de `runApp` y le pasa a `App` la lista de cabañas.
- `App` registra **una ruta por cabaña** (`/cabanas/casa-del-arbol`, etc.). Agregar una cabaña al JSON agrega su página en el siguiente build, sin tocar el código.
- Para el criterio 6 (una cabaña que no existe) se registra la ruta `/404.html`. Jaspr la genera como archivo `build/jaspr/404.html` (las rutas con extensión no se convierten en carpeta), y ese es el archivo que muestran Firebase Hosting y `serve` (el que usa el CI) cuando una URL no existe.

## Contenido compartido: `Imagen` y `Seo` pasan a `lib/core/domain/`

El plan 001 decía que se moverían cuando otra feature los necesitara, y este es ese momento. Se actualizan los imports de `home` y sus tests siguen igual. Es un `refactor:` separado.

## Domain (`lib/features/cabanas/domain/`, Dart puro)

| Tipo | Nombre | Responsabilidad |
|---|---|---|
| Entidad | `Cabana` | `id` (slug), `nombre`, `descripcion`, `capacidad` (`int?`: `null` = por confirmar), `comodidades` (`List<String>`), `precio` (`PrecioEstadia`), `estadiaMinimaNoches`, `fotos` (`List<Imagen>`, al menos 1), `metaDescripcion`. Valida que el `id` sea un slug (`^[a-z0-9]+(-[a-z0-9]+)*$`), que haya al menos una foto y que `estadiaMinimaNoches ≥ 1`. |
| Value object | `PrecioEstadia` | `dolares` (int > 0) y `noches` (int > 0): "$405 por 5 noches". |
| Entidad | `CatalogoCabanas` | `cabanas` y `seo` (de la página `/cabanas`). Valida que no haya ids repetidos. |
| Repositorio (interfaz) | `CabanaRepository` | `Future<CatalogoCabanas> obtenerCatalogo()` |
| Caso de uso | `ObtenerCatalogoCabanas` | `call()` → catálogo completo |
| Caso de uso | `ObtenerCabana` | `call(String id)` → `Cabana?` (`null` si no existe) |

Igual que en la 001, estos casos de uso corren solo en el build: si el JSON está mal, **el build falla** (no se usa `Result<T>`).

## Data (`lib/features/cabanas/data/`)

| Tipo | Nombre | Fuente |
|---|---|---|
| Modelo | `CatalogoCabanasModel` | `fromJsonString` → entidad. Mensajes de error con la ruta del campo (`cabanas[1].precio.dolares`). |
| Datasource | `CabanasLocalDataSource` | `content/cabanas.json` (`dart:io`, solo en el pre-render) |
| Repositorio (impl) | `CabanaRepositoryImpl` | Usa el datasource y **guarda el resultado en memoria** (el build lo pide una vez por página). |

Formato de `content/cabanas.json` (los textos que faltan quedan como `PENDIENTE`; `capacidad: null` hasta que la familia la confirme):

```json
{
  "seo": { "titulo": "Cabañas – Tree Tops Lodge", "descripcion": "PENDIENTE" },
  "cabanas": [
    {
      "id": "casa-del-arbol",
      "nombre": "Casa del Árbol",
      "descripcion": "PENDIENTE",
      "capacidad": null,
      "comodidades": ["PENDIENTE"],
      "precio": { "dolares": 405, "noches": 5 },
      "estadiaMinimaNoches": 5,
      "fotos": [{ "ruta": "/images/cabanas/casa-del-arbol-provisional.svg", "alt": "Foto provisional de la Casa del Árbol (pendiente)" }],
      "metaDescripcion": "PENDIENTE"
    }
  ]
}
```
(Lo mismo para `casa-de-piedra` con $495 y `cabana-ilalo` con $350.)

## Presentation (`lib/features/cabanas/presentation/`)

| Ruta | Página | Componentes | ¿`@client`? |
|---|---|---|---|
| `/cabanas` | `CabanasPage` (reemplaza la provisional de la 001): `h1` "Cabañas" y una lista de `CabanaCard` | `CabanaCard(cabana)`: `article` con `h2` que contiene el enlace al detalle, foto con `alt`, capacidad y precio | No |
| `/cabanas/<id>` (una por cabaña) | `CabanaDetallePage(cabana)`: `h1` = nombre, `Document.head` con "<nombre> – Tree Tops Lodge" y `metaDescripcion` | `CabanaDetalle`: descripción, capacidad, `ul` de comodidades, precio, "Estadía mínima: 5 noches", galería y enlace "Consultar disponibilidad" → `#disponibilidad`. `SeccionDisponibilidad`: `section#disponibilidad` con `h2` "Disponibilidad" y un texto provisional (el calendario es la spec 003). | No (la spec 003 agrega el `@client` dentro de esa sección) |
| `/404.html` | `NoEncontradaPage`: `h1` "Página no encontrada" y enlace "Cabañas" | — | No |

Formato compartido en `lib/core/presentation/formatos.dart`: `textoPrecio(PrecioEstadia)` → "$405 por 5 noches" y `textoCapacidad(int?)` → "Hasta 4 huéspedes" / "Capacidad por confirmar". Son funciones puras con test unitario.

Componentes puros que reciben entidades: se prueban con `testComponents` sin tocar archivos.

## Inyección de dependencias (`lib/app/di.dart`)

- `CabanasLocalDataSource` (lazy singleton)
- `CabanaRepository` → `CabanaRepositoryImpl` (lazy singleton, con caché)
- `ObtenerCatalogoCabanas`, `ObtenerCabana` (factory)

`main.server.dart` pasa a ser `async`: `configurarDependencias()` → `await sl<ObtenerCatalogoCabanas>()()` → `runApp(Document(... body: App(catalogo: catalogo)))`.

## Pasos BDD nuevos (`features/steps/cabanas.steps.ts`)

Se localiza por rol y texto: `getByRole('article')` filtrado por el nombre de la cabaña, `getByRole('navigation')`, `getByRole('list')`. El paso "que abro la página X aunque no exista" no exige respuesta 2xx. Para la sección de disponibilidad se comprueba que la URL termina en `#disponibilidad` y que el encabezado "Disponibilidad" es visible.

## Decisiones y alternativas descartadas

- **Rutas generadas desde el JSON** en vez de escribirlas a mano en `app.dart`: así se cumple "si se cambia el contenido, no cambia el código".
- **`capacidad: null`** en lugar de `"PENDIENTE"`: el tipo sigue siendo numérico y la interfaz muestra "Capacidad por confirmar".
- **Un `h2` con el enlace dentro de cada tarjeta**, en vez de hacer clicable toda la tarjeta: cada tarjeta tiene un único enlace con nombre accesible ("Casa de Piedra"), que es lo que pide el criterio 3.
- **Imágenes provisionales SVG** por cabaña (igual que en la 001), con un `alt` que dice que son provisionales.

## Ajustes durante la implementación
- `formatos.dart` vive en `lib/features/cabanas/presentation/` y no en `lib/core/presentation/`: recibe `PrecioEstadia`, que es de cabañas, y `core` no debe depender de una feature.
- `NoEncontradaPage` vive en `lib/core/` porque no es de una feature en particular.
- **Bug detectado por el BDD (criterio 5):** Jaspr agrega `<base href="/">` al documento, así que un enlace `href="#disponibilidad"` llevaba a `/#disponibilidad` (la página de inicio). El enlace ahora usa la ruta completa `/cabanas/<id>#disponibilidad`, y el step BDD comprueba que la URL sea la de una cabaña. Cualquier enlace a un ancla dentro de la misma página debe usar la ruta completa.

## Riesgos

- Mientras el contenido tenga `PENDIENTE`, no se fusiona a `main` (igual que en la 001), salvo que se decida lo contrario.
- `jaspr serve` (en local) no sirve `404.html` para URLs desconocidas. El escenario del criterio 6 se valida con el build (CI, `serve`), que es lo que se despliega.
