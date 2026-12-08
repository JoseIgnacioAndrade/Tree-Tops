# Spec 007 – Calendarios vinculados con Airbnb

- **Estado:** Aprobada (2026-12-07: el autor eligió sincronizar con GitHub Actions + Secrets y solo en el sentido Airbnb → web)
- **Rama:** `feature/007-airbnb`
- **Ruta(s):** ninguna nueva. Cambia lo que muestra el calendario de `/cabanas/<id>` (spec 003).

## Problema / objetivo
Las tres cabañas también se alquilan por Airbnb. Si una noche está reservada o bloqueada en Airbnb y la web la muestra libre, un huésped puede pedirla y la familia tiene que rechazarla, o se reserva dos veces. Airbnb publica un calendario iCal por cabaña con un **enlace secreto**. Quien tenga ese enlace ve las fechas ocupadas y datos parciales de los huéspedes (por ejemplo, los últimos dígitos del teléfono). Por eso el enlace no puede estar en el código ni en el navegador.

## Usuarios
- Huésped potencial: ve en la web las noches ocupadas por Airbnb.
- Familia administradora: no tiene que copiar a mano las reservas de Airbnb.

## Historias de usuario
- Como huésped quiero que el calendario muestre ocupadas las noches ya tomadas en Airbnb para no pedir fechas que no están libres.
- Como familia quiero que la web se actualice sola con Airbnb para no tener que copiar las reservas a mano.
- Como familia quiero que los enlaces secretos de Airbnb no se publiquen para proteger las fechas y los datos de mis huéspedes.

## Criterios de aceptación
1. **Dado** que una cabaña tiene en Airbnb una reserva o un bloqueo ("Reserved" o "Airbnb (Not available)") con llegada A y salida S, **cuando** se sincronizan los calendarios, **entonces** las noches desde A hasta la anterior a S aparecen como "Ocupada" en el calendario de esa cabaña. El día S (salida) no se ocupa.
2. **Dado** que una noche estaba ocupada por Airbnb, **cuando** desaparece del calendario de Airbnb (se canceló o se desbloqueó) y se sincroniza, **entonces** vuelve a estar libre.
3. **Dado** que una noche está ocupada por una reserva aprobada en la web (spec 005), **cuando** se sincroniza, **entonces** sigue ocupada y no cambia, aunque Airbnb también la tenga o no la tenga.
4. **Dado** que el calendario de Airbnb de una cabaña no responde o no es un iCal válido, **cuando** se sincroniza, **entonces** las noches de esa cabaña quedan como estaban (no se libera ninguna), las demás cabañas se sincronizan igual y la sincronización termina con error indicando la cabaña, **sin** mostrar el enlace.
5. **Dado** que se sincronizó, **entonces** de cada noche de Airbnb solo se guarda la cabaña, la fecha y el origen `airbnb`. Nunca se guardan el nombre, el teléfono, la descripción ni el código de la reserva.
6. **Dado** el sitio construido, **entonces** ningún archivo contiene un enlace de calendario de Airbnb.
7. **Dado** que un visitante intenta con un script crear, cambiar o borrar una noche de Airbnb en `ocupacion`, **entonces** Firestore lo rechaza (pruebas de reglas).

## Requisitos no funcionales
- **Dónde corre:** un workflow de GitHub Actions (`sincronizar-airbnb.yml`), **cada hora** y también a mano (*Run workflow*). Escribe en Firestore con una cuenta de servicio; las reglas no cambian para los visitantes.
- **Secretos:** los enlaces van en GitHub Secrets (`AIRBNB_ICAL_<CABAÑA>`, por ejemplo `AIRBNB_ICAL_CABANA_ILALO`) y, para usarlos en local, en un archivo `.env` que git ignora. El registro de la sincronización muestra solo la cabaña y la cantidad de noches agregadas y liberadas.
- **Rango:** solo noches desde hoy hasta 18 meses adelante. Las noches pasadas no se tocan.
- **Idempotente:** sincronizar dos veces seguidas no cambia nada la segunda vez.
- Una cabaña sin enlace configurado se omite (no es error).

## Fuera de alcance
- Enviar a Airbnb las reservas aprobadas en la web (sentido web → Airbnb). Por ahora la familia las bloquea a mano en Airbnb.
- Mostrar en el panel cuáles noches vienen de Airbnb.

## Contenido necesario (lo aporta la familia)
- [x] Enlace iCal de Airbnb de cada cabaña (guardados como Secrets, nunca en el repositorio)
- [ ] Proyecto de Firebase en producción y cuenta de servicio con permiso de escritura en Firestore (ver `docs/despliegue.md`)

## SEO
- Sin cambios.
