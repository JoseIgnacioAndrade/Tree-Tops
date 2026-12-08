# Spec 004 – Solicitud de reserva

- **Estado:** Aprobada
- **Rama:** `feature/004-reserva`
- **Ruta(s):** `/reservar?cabana=<id>&llegada=AAAA-MM-DD&salida=AAAA-MM-DD` (formulario `@client`)

## Problema / objetivo
Cuando el huésped ya eligió la cabaña y las fechas, necesita enviar su pedido en un solo paso, sin cambiar de canal. La familia necesita recibir cada solicitud **completa y en un solo lugar** (Firestore) para aprobarla o rechazarla (spec 005). Este es el **flujo principal** del MVP.

## Usuarios
- Huésped potencial
- Familia (recibe la solicitud)

## Historias de usuario
- Como huésped quiero enviar mi solicitud con mis datos de contacto para que la familia me confirme la reserva.
- Como huésped quiero saber si me faltó un dato o escribí algo mal antes de enviar, para no perder la solicitud.
- Como huésped quiero ver una confirmación clara con el resumen de lo que pedí para saber que llegó.
- Como familia quiero que cada solicitud llegue completa y como *pendiente* para revisarla yo antes de confirmar.

## Criterios de aceptación
1. **Dado** que llego a `/reservar` desde la disponibilidad (spec 003), **entonces** veo un resumen con la cabaña, las fechas, el número de noches y el precio de referencia ("$<precio> por 5 noches"; si son más de 5 noches, también "La familia te confirmará el precio total"), y los campos "Nombre", "Correo electrónico", "Teléfono", "Número de huéspedes" y "Mensaje (opcional)".
2. **Dado** que estoy en el formulario, **cuando** pulso "Enviar solicitud" con campos obligatorios vacíos, **entonces** veo un mensaje de error junto a cada campo vacío, el foco va al primer error y no se envía nada.
3. **Dado** que estoy en el formulario, **cuando** escribo un correo con formato inválido, **entonces** veo "Escribe un correo válido".
4. **Dado** que estoy en el formulario, **cuando** indico más huéspedes que la capacidad de la cabaña, **entonces** veo "Esta cabaña admite hasta N huéspedes".
5. **Dado** que completé el formulario correctamente, **cuando** pulso "Enviar solicitud", **entonces** veo "¡Solicitud enviada!" con el resumen de mi pedido y el aviso de que la familia la confirmará; **y** la solicitud queda guardada con estado *pendiente*.
6. **Dado** que pulsé "Enviar solicitud", **mientras** se envía, **entonces** el botón dice "Enviando…" y está desactivado; si hago doble clic, se crea **una sola** solicitud.
7. **Dado** que falla la conexión al enviar, **entonces** veo "No pudimos enviar tu solicitud. Inténtalo de nuevo", **y** lo que escribí sigue en el formulario.
8. **Dado** que las fechas elegidas se ocuparon mientras llenaba el formulario, **cuando** envío, **entonces** veo "Esas fechas ya no están disponibles" y un enlace para elegir otras.
9. **Dado** que abro `/reservar` sin cabaña o sin fechas válidas (por ejemplo, una salida anterior a la llegada, fechas pasadas o menos de 5 noches), **entonces** veo "Elige primero una cabaña y tus fechas" con un enlace a "Cabañas".

## Requisitos no funcionales
- **Validación en dos niveles:** en `domain` (caso de uso `SolicitarReserva`) y en las **reglas de Firestore** (los campos y tipos permitidos, longitudes máximas, `estado == 'pendiente'` y **salida − llegada ≥ 5 días**). Nunca se confía solo en la interfaz.
- **Datos mínimos:** se pide solo lo necesario para contactar al huésped. El visitante solo puede **crear** solicitudes; nunca leer las suyas ni las de otros.
- **Contacto:** se exige un correo **o** un teléfono (al menos uno). Si falta ninguno de los dos, se muestra "Escribe un correo o un teléfono".
- Límites de longitud: nombre ≤ 80, mensaje ≤ 500 caracteres. El texto se muestra escapado en el panel (sin HTML).
- En desarrollo, en la demo y en las pruebas **solo se usan datos ficticios** (Firebase Emulator).

## Contenido necesario (lo aporta la familia)
- [ ] Texto del aviso de privacidad: `PENDIENTE` (mientras tanto, un texto provisional del equipo que dice qué datos se guardan y para qué)
- [ ] Tiempo de respuesta para el mensaje de confirmación: `PENDIENTE` (mientras tanto: "La familia revisará tu solicitud y te contactará")
- [ ] Política de cancelación o de depósito: `PENDIENTE` (no se muestra hasta que exista)

## SEO
- Título: "Solicitar reserva – Tree Tops Lodge"
- `noindex`: es una página de flujo y no debe aparecer en buscadores.

## Fuera de alcance
- Pagos y depósitos en línea.
- Que la familia reciba un correo o WhatsApp automático al llegar una solicitud.
- Que el huésped pueda consultar o cancelar su solicitud.
- Protección anti-spam avanzada (CAPTCHA, App Check). Se evaluará en `docs/seguridad.md`.

## Decisiones (antes: preguntas abiertas)
- **Contacto:** basta con correo **o** teléfono (al menos uno).
- **País o nacionalidad:** no se piden (datos mínimos).
- **Más de 5 noches:** no se calcula un total; se muestra "La familia te confirmará el precio total".
- **Página de inicio:** el botón "Reservar" lleva a `/cabanas` (spec 001, ya actualizada).
- **Pruebas:** contra Firebase Emulator, con datos ficticios y la misma fecha fija que en la spec 003.
