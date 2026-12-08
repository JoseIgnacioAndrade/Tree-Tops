# Spec 003 – Consulta de disponibilidad

- **Estado:** Aprobada
- **Rama:** `feature/003-disponibilidad`
- **Ruta(s):** sección `#disponibilidad` dentro de `/cabanas/<id>` (componente `@client`)

## Problema / objetivo
Hoy, para saber si una cabaña está libre hay que escribir y esperar a que la familia responda. El huésped debe poder ver por sí mismo qué noches están libres y elegir sus fechas antes de pedir la reserva. Así llegan menos consultas que terminan en "esas fechas ya están ocupadas".

## Usuarios
- Huésped potencial

## Historias de usuario
- Como huésped potencial quiero ver en un calendario qué noches están ocupadas en una cabaña para elegir fechas que sí estén libres.
- Como huésped potencial quiero seleccionar la llegada y la salida y ver cuántas noches son para confirmar que elegí bien.
- Como huésped potencial quiero continuar a la solicitud de reserva con mis fechas ya cargadas para no volver a escribirlas.

## Criterios de aceptación
> **Actualizado por la spec 008 (2026-12-07):** en las cabañas con enlace de Airbnb, "Continuar con la reserva" se llama "Reservar en Airbnb" y abre Airbnb con las fechas. La solicitud directa (criterio 7) queda como enlace "o solicitar directamente a la familia".

1. **Dado** que abro el detalle de una cabaña, **entonces** veo un calendario del mes actual en el que las noches ocupadas dicen "Ocupada" (en texto, no solo con color).
2. **Dado** que veo el calendario, **cuando** hago clic en "Mes siguiente", **entonces** veo el mes siguiente; **y** el botón "Mes anterior" está desactivado cuando estoy en el mes actual.
3. **Dado** que veo el calendario, **entonces** no puedo seleccionar fechas anteriores a hoy.
4. **Dado** que veo el calendario, **cuando** selecciono una fecha de llegada y una de salida libres con 5 noches o más, **entonces** veo el resumen "N noches: del <llegada> al <salida>" y el botón "Continuar con la reserva" se activa.
5. **Dado** que veo el calendario, **cuando** selecciono un rango libre de **menos de 5 noches**, **entonces** veo el mensaje "La estadía mínima es de 5 noches" y el botón "Continuar con la reserva" sigue desactivado.
6. **Dado** que veo el calendario, **cuando** selecciono un rango que incluye una noche ocupada, **entonces** veo el mensaje "Esas fechas no están disponibles" y el botón "Continuar con la reserva" sigue desactivado.
7. **Dado** que elegí un rango libre de 5 noches o más, **cuando** hago clic en "Continuar con la reserva", **entonces** llego a la solicitud de reserva (spec 004) con la cabaña y las fechas ya cargadas.
8. **Dado** que no se puede consultar la disponibilidad (falla la red o Firestore), **entonces** veo "No pudimos cargar la disponibilidad" y un botón "Reintentar"; **cuando** lo pulso y la conexión vuelve, **entonces** veo el calendario.
9. **Dado** que estoy en el calendario, **entonces** puedo moverme entre los días, seleccionarlos y cambiar de mes **solo con el teclado**.

## Requisitos no funcionales
- La disponibilidad se lee de la colección pública `ocupacion` (ver `docs/arquitectura.md` §3). El visitante **nunca** lee `reservas`.
- Mientras se carga, el calendario muestra un estado "Cargando…" que los lectores de pantalla anuncian (`aria-live`).
- La estadía mínima (5 noches) se lee de `content/cabanas.json` (`estadiaMinimaNoches`), no se fija en el código.
- La lógica (noches de un rango, estadía mínima, solapamiento con noches ocupadas, fechas pasadas) vive en `domain` y se prueba con un reloj inyectado, sin depender de la fecha real.
- La salida es exclusiva: con llegada el 10 y salida el 12 se ocupan **2 noches** (la del 10 y la del 11).

## Contenido necesario (lo aporta la familia)
- [x] Estadía mínima: 5 noches (las tres cabañas)
- [x] Estadía máxima: no hay
- [x] Anticipación: hasta 12 meses (decisión del equipo; la familia puede cambiarla en `content/`)
- [ ] Horarios de check-in y check-out: `PENDIENTE` (se muestran junto al resumen cuando existan)

## SEO
- No aplica: el calendario es interactivo y no se indexa. El SEO de la página lo define la spec 002.

## Fuera de alcance
- Mostrar precios o totales.
- Bloquear fechas mientras alguien llena el formulario (las solicitudes pendientes **no** ocupan noches; solo las aprobadas).
- Sincronizar con Booking o Airbnb.

## Decisiones (antes: preguntas abiertas)
- **Estadía mínima:** 5 noches. **Máxima:** no hay.
- **Horizonte:** se puede navegar hasta 12 meses después del mes actual. El botón "Mes siguiente" se desactiva en el último mes (valor `mesesHaciaAdelante: 12` en `content/`).
- **Solicitudes pendientes:** **no** se muestran ni ocupan noches; solo las aprobadas. Así no se exponen datos de solicitudes, y las que estén en conflicto se resuelven al aprobar (spec 005).
- **Pruebas:** los escenarios BDD corren contra Firebase Emulator con datos ficticios precargados (noches ocupadas conocidas) y una fecha fija, para que el resultado no dependa del día en que se ejecutan.
