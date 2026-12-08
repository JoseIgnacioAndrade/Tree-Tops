# Spec 009 – Pulido visual

- **Estado:** Aprobada (2026-12-07: el autor pidió que el sitio se vea más profesional y ordenado, sin cambiar nada de lo funcional)
- **Rama:** `feature/009-pulido-visual`
- **Ruta(s):** todas

## Problema / objetivo
El sitio funciona, pero algunas pantallas se ven sueltas: secciones sin contenedor, una lista larga de comodidades con viñetas, enlaces subrayados donde se espera un botón, esquinas rectas y formularios sin marco. El objetivo es un aspecto más profesional y ordenado con **solo cambios de estilo**.

## Cambios (solo CSS)
- **Formas y tamaños consistentes:** tarjetas con esquinas de 18 px, campos de 12 px y botones redondeados (píldora).
- **Detalle de cabaña:**
  - capacidad, precio y estadía como etiquetas;
  - "Consultar disponibilidad" con forma de botón;
  - cada sección (Descripción, Comodidades, Fotos, Disponibilidad) en una tarjeta;
  - comodidades en una cuadrícula de etiquetas con ✓ en lugar de una lista con viñetas.
- **Calendario:** días con esquinas redondeadas, días de la semana más discretos, más aire.
- **Formularios (reserva y panel):** cada formulario en una tarjeta; campos más altos con foco dorado; el botón de enviar como botón principal dorado.
- **Panel:** el inicio de sesión en una tarjeta angosta y los datos de cada solicitud en dos columnas.
- **Títulos de las páginas internas:** una línea dorada corta debajo.
- **Pie de página:** enlaces sin subrayado (subrayado al pasar el mouse).

## Criterios de aceptación
1. **Dado** cualquier escenario BDD de las specs 001–008, **entonces** sigue pasando sin cambios. Nada funcional cambia.
2. **Dado** que abro `/`, `/cabanas`, `/cabanas/casa-de-piedra`, `/reservar` (con una cabaña y fechas) o `/panel`, **entonces** la revisión automática de accesibilidad (axe) no encuentra problemas.
3. **Dado** que abro `/cabanas/casa-de-piedra`, `/reservar` o `/panel` en un celular (375 px), **entonces** no hay desplazamiento horizontal.
4. **Dado** que el calendario muestra noches ocupadas, **entonces** la revisión de accesibilidad no encuentra problemas: el nombre accesible de un día ocupado empieza con lo que se ve ("10 Ocupada") y sigue con el mes y el año: "10 ocupada, enero de 2027" (WCAG 2.5.3, etiqueta en el nombre). Los días libres y pasados no cambian ("20 de enero de 2027, libre").

## Decisiones
- El criterio 4 es el único cambio que no es CSS: corrige un problema de accesibilidad previo de la spec 003 (axe `label-content-name-mismatch`). Aprobado por el usuario el 2026-12-07.

## Fuera de alcance
- Cambios de textos, de comportamiento o de estructura de las páginas (salvo el criterio 4).
