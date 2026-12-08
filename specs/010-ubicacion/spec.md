# Spec 010 – Ubicación de las cabañas

- **Estado:** Aprobada (2026-12-07: el autor pidió mostrar la ubicación, aunque sea aproximada, en el sector de Alangasí, en las tres cabañas)
- **Rama:** `feature/010-ubicacion`
- **Ruta(s):** `/cabanas`, `/cabanas/<id>`

## Problema / objetivo
El huésped no sabe dónde quedan las cabañas: el sitio solo dice "A 35 minutos de Quito". Antes de reservar quiere saber el sector y verlo en un mapa.

## Usuarios
- Huésped potencial (nacional / extranjero)

## Historias de usuario
- Como huésped quiero ver en qué sector está la cabaña y abrirlo en un mapa para calcular cómo llegar.

## Criterios de aceptación
1. **Dado** que abro el detalle de cualquiera de las tres cabañas, **entonces** veo la sección "Ubicación" con el texto "Alangasí, Quito, Ecuador" y el aviso de que es una ubicación aproximada.
2. **Dado** la sección "Ubicación", **entonces** el enlace "Ver en el mapa" abre Google Maps con la búsqueda "Alangasí, Quito, Ecuador" en una **pestaña nueva** (`rel="noopener noreferrer"`) y avisa a los lectores de pantalla que se abre en una pestaña nueva.
3. **Dado** que abro `/cabanas` o la sección "Nuestras cabañas" del inicio, **entonces** cada tarjeta muestra "Alangasí, Quito".
4. **Dado** una cabaña sin `ubicacion` en `content/cabanas.json`, **entonces** no se muestra la sección ni el dato en la tarjeta (el campo es opcional).
5. **Dado** que abro `/cabanas`, **entonces** la descripción para buscadores ya no es `PENDIENTE` y menciona Alangasí.

## Contenido necesario (lo aporta la familia)
- [x] Sector de las tres cabañas: Alangasí (2026-12-07)
- [ ] Opcional: dirección o punto exacto, si la familia quiere publicarlo

## Decisiones
- **Ubicación aproximada a propósito:** se publica el sector (la parroquia de Alangasí), no la dirección. Es lo que pidió el autor y evita publicar el domicilio de la familia.
- **Enlace de búsqueda en vez de mapa incrustado:** un enlace `https://www.google.com/maps/search/?api=1&query=…` (formato documentado de Google Maps URLs, sin clave de API) no carga código de terceros en el sitio ni coordenadas inventadas.
- El texto viene de `content/cabanas.json` (campo `ubicacion` por cabaña), así cada cabaña puede tener la suya más adelante.
