# Spec 008 – Reservar en Airbnb desde el calendario

- **Estado:** Aprobada (2026-12-07: el autor eligió Airbnb como opción principal, con la solicitud directa a la familia como alternativa, y que Airbnb se abra en una pestaña nueva)
- **Rama:** `feature/008-reservar-airbnb`
- **Ruta(s):** calendario de `/cabanas/<id>` (spec 003)
- **Cambia:** los criterios 4 a 7 de la spec 003. El botón "Continuar con la reserva" pasa a ser "Reservar en Airbnb", y la solicitud directa queda como enlace secundario.

## Problema / objetivo
La familia ya gestiona sus reservas en Airbnb (pagos, mensajes, reseñas). Quien elige fechas en la web debería poder terminar la reserva ahí mismo, con las fechas ya puestas. Quien prefiera tratar directamente con la familia conserva el formulario de la spec 004.

## Usuarios
- Huésped potencial (nacional / extranjero)

## Historias de usuario
- Como huésped quiero pasar a Airbnb con mis fechas ya elegidas para reservar y pagar sin volver a buscarlas.
- Como huésped quiero poder pedir la reserva directamente a la familia si no uso Airbnb.

## Criterios de aceptación
1. **Dado** que elegí en el calendario de una cabaña un rango libre de 5 noches o más, **entonces** veo el enlace "Reservar en Airbnb". El enlace va a la página de esa cabaña en Airbnb con `check_in` = llegada y `check_out` = salida, abre en una **pestaña nueva** (con `rel="noopener noreferrer"`) y avisa a los lectores de pantalla "se abre en una pestaña nueva".
2. **Dado** el mismo rango, **entonces** también veo el enlace "o solicitar directamente a la familia", que lleva a la solicitud de reserva (spec 004) con la cabaña y las fechas cargadas.
3. **Dado** que todavía no elegí un rango válido (sin fechas, menos noches que el mínimo o con noches ocupadas), **entonces** "Reservar en Airbnb" está desactivado y no aparece la solicitud directa.
4. **Dado** una cabaña sin enlace de Airbnb en `content/cabanas.json`, **entonces** el calendario funciona como antes: "Continuar con la reserva" lleva a la solicitud directa.
5. **Dado** `content/cabanas.json`, **entonces** el enlace de cada cabaña es su página pública de Airbnb (`https`) sin parámetros para compartir ni de seguimiento.

## Contenido necesario (lo aporta la familia)
- [x] Enlace de Airbnb de cada cabaña (entregados el 2026-12-07)

## Decisiones
- El enlace de la habitación es **público** (no es el enlace secreto del calendario de la spec 007): puede ir en el contenido y en el HTML.
- No se pasa la cantidad de huéspedes: el calendario no la pregunta, y Airbnb la pide.
- Se usa un `<a>` real (no `window.open`): funciona sin bloqueadores de ventanas y se puede abrir con el teclado o con clic derecho.

## Fuera de alcance
- Mostrar el precio de Airbnb o reservar sin salir de la web.

## SEO
- Sin cambios.
