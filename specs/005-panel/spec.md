# Spec 005 – Panel de la familia (aprobar o rechazar solicitudes)

- **Estado:** Aprobada
- **Rama:** `feature/005-panel`
- **Ruta(s):** `/panel` (componente `@client`, con acceso restringido)

## Problema / objetivo
Las solicitudes (spec 004) llegan como *pendientes*. La familia necesita un lugar privado donde verlas y decidir. Al **aprobar** una, sus noches deben pasar a estar ocupadas sin riesgo de reservar dos veces la misma noche. Ninguna reserva se confirma sin que una persona de la familia lo decida (**control humano**).

## Usuarios
- Familia administradora (una o más cuentas)

## Historias de usuario
- Como familia quiero iniciar sesión en un panel privado para que nadie más vea los datos de los huéspedes.
- Como familia quiero ver las solicitudes pendientes, ordenadas por fecha de llegada, para atender primero las más próximas.
- Como familia quiero aprobar una solicitud y que sus fechas queden bloqueadas para no aceptar dos reservas en las mismas noches.
- Como familia quiero rechazar una solicitud para mantener la lista al día.

## Criterios de aceptación
1. **Dado** que abro `/panel` sin haber iniciado sesión, **entonces** veo el formulario "Iniciar sesión" (correo y contraseña) y **no** veo ninguna solicitud.
2. **Dado** que estoy en el inicio de sesión, **cuando** escribo credenciales incorrectas, **entonces** veo "Correo o contraseña incorrectos", sin indicar cuál de los dos falló.
3. **Dado** que inicio sesión con una cuenta que **no** es de la familia, **entonces** veo "No tienes acceso a este panel" y ninguna solicitud.
4. **Dado** que inicio sesión como familia, **entonces** veo las solicitudes *pendientes* ordenadas por fecha de llegada, cada una con la cabaña, las fechas, las noches, los huéspedes, el nombre, el contacto y el mensaje.
5. **Dado** que veo una solicitud pendiente, **cuando** pulso "Aprobar", **entonces** se me pide confirmar ("¿Aprobar la reserva de <nombre> en <cabaña> del <llegada> al <salida>?"); **y** si cancelo, no cambia nada.
6. **Dado** que confirmé la aprobación, **entonces** la solicitud desaparece de las pendientes y aparece en "Aprobadas", **y** sus noches se muestran como "Ocupada" en el calendario público (spec 003).
7. **Dado** que apruebo una solicitud cuyas noches se solapan con una reserva ya aprobada, **entonces** veo "No se puede aprobar: <fechas> ya están ocupadas en <cabaña>" y la solicitud sigue *pendiente*; **no** se ocupa ninguna noche.
8. **Dado** que veo una solicitud pendiente, **cuando** pulso "Rechazar" y lo confirmo, **entonces** la solicitud pasa a "Rechazadas" y no ocupa noches.
9. **Dado** que tengo la sesión iniciada, **cuando** pulso "Cerrar sesión", **entonces** vuelvo al formulario de inicio de sesión y no veo ninguna solicitud.

## Requisitos no funcionales
- **Autorización en el servidor:** las reglas de Firestore permiten leer y actualizar `reservas` y escribir `ocupacion` **solo** si existe `admins/{uid}`. La interfaz que oculta botones no es la protección real.
- **Aprobación atómica:** cambiar el estado de la reserva y crear sus noches en `ocupacion` (con la precondición `exists=false`) ocurren en **un único commit** (ver `docs/arquitectura.md` §3).
- **Pruebas de reglas:** con Firebase Emulator se comprueba que un visitante y un usuario no administrador **no** pueden leer `reservas` ni escribir `ocupacion`.
- El token de sesión se guarda solo en memoria. Al recargar la página hay que volver a iniciar sesión.
- La página `/panel` es `noindex` y no aparece en el menú público.
- Las cuentas de la familia se crean a mano en la consola de Firebase. No hay registro público.

## Contenido necesario (lo aporta la familia)
- [ ] Cantidad de cuentas del panel: `PENDIENTE` (para el desarrollo y la demo se usa una cuenta ficticia, solo en Firebase Emulator)

## SEO
- Título: "Panel – Tree Tops Lodge" · `noindex, nofollow`

## Fuera de alcance
- Crear reservas a mano desde el panel (por ejemplo, las que llegan por teléfono).
- Editar o cancelar una reserva ya aprobada.
- Notificar automáticamente al huésped (la familia le escribe por su cuenta).
- Recuperar la contraseña desde el sitio (se hace desde la consola de Firebase).

## Decisiones (antes: preguntas abiertas)
- **Cancelar una reserva aprobada:** queda **fuera del MVP**. Si hace falta, la familia lo hace desde la consola de Firebase, y se propone como spec futura.
- **Sesión:** dura solo en memoria (no se guarda el token en el navegador). Es menos cómodo, pero reduce el riesgo de robo de sesión. Se documenta en `docs/seguridad.md`.
- **Bloquear noches a mano** (mantenimiento, uso familiar): queda **fuera del MVP** (spec futura).
- **Control humano:** la confirmación antes de aprobar o rechazar (criterios 5 y 8) es el *checkpoint* de human-in-the-loop del proyecto.
