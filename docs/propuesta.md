# Propuesta – Tree Tops: web y reservas para un lodge de 3 cabañas

**Curso:** Programación Asistida de Aplicaciones (USFQ, 2026-10) · **Proyecto final**
**Modalidad:** proyecto **individual** (Jose), según la opción de la sección 2 de las indicaciones. Se mantiene el mismo alcance que en pareja, planteado como un MVP acotado.
**Repositorio:** *pendiente (enlace de GitHub)*

## 1. Problema

Tree Tops es un lodge familiar con **3 cabañas**: la Casa del Árbol ($405 por 5 noches), la Casa de Piedra ($495) y la Cabaña Ilaló ($350), con una estadía mínima de 5 noches. Hoy las consultas y reservas llegan por canales sueltos (mensajes, llamadas, redes sociales), la familia lleva la disponibilidad a mano y no hay un sitio propio que muestre el lugar. Esto trae tres problemas concretos:

1. El huésped potencial no puede ver las cabañas ni saber si hay disponibilidad sin escribir y esperar una respuesta.
2. La familia puede aceptar dos reservas para la misma cabaña y las mismas fechas (*overbooking*), porque la disponibilidad no está en un solo lugar.
3. Sin una web propia, el lodge depende de terceros para aparecer en buscadores.

## 2. Usuarios

| Usuario | Qué necesita |
|---|---|
| **Huésped potencial** (nacional o extranjero) | Ver las cabañas, consultar la disponibilidad por fechas y enviar una solicitud de reserva. |
| **Familia administradora** | Ver las solicitudes, aprobarlas o rechazarlas y tener la disponibilidad siempre al día. |

## 3. MVP (alcance)

**Flujo principal (de punta a punta):**
el huésped elige una cabaña → consulta las fechas disponibles → envía una solicitud (nombre, contacto, fechas, número de huéspedes) → la solicitud se guarda como *pendiente* → la familia la aprueba o rechaza en un panel → las fechas aprobadas dejan de aparecer como disponibles.

| # | Funcionalidad | Spec |
|---|---|---|
| 1 | Página de inicio: qué es el lodge y un botón para reservar | `specs/001-home` |
| 2 | Catálogo de las 3 cabañas y página de detalle de cada una (fotos, capacidad, descripción) | `specs/002-cabanas` |
| 3 | Consulta de disponibilidad por cabaña y rango de fechas | `specs/003-disponibilidad` |
| 4 | Solicitud de reserva con validación de datos y sin fechas solapadas | `specs/004-reserva` |
| 5 | Panel de la familia (con acceso restringido) para aprobar o rechazar solicitudes; la aprobación es un paso con **control humano** | `specs/005-panel` |

**Fuera del MVP:** pagos en línea, versión en inglés, reseñas, sincronización con Booking o Airbnb y notificaciones por correo o WhatsApp.

## 4. Tecnología (resumen; el detalle irá en `docs/arquitectura.md`)

- **Frontend:** Dart + [Jaspr](https://jaspr.site). Las páginas de contenido se pre-renderizan (buenas para el SEO) y la disponibilidad, la reserva y el panel se hacen con componentes interactivos (`@client`).
  *Por qué no Flutter:* el producto es un sitio que debe aparecer en buscadores y cargar rápido. Flutter Web genera un canvas difícil de indexar, mientras que Jaspr genera HTML real y conserva el mismo lenguaje (Dart) que el resto del curso.
- **Datos persistentes:** Cloud Firestore (plan gratuito Spark), con colecciones de cabañas, reservas y usuarios administradores, y reglas de seguridad que impiden que un visitante lea las reservas de otros.
- **Arquitectura:** Clean Architecture (`domain` / `data` / `presentation`) + SOLID; casos de uso como `ConsultarDisponibilidad` y `SolicitarReserva`.
- **Calidad y entrega:** SDD → BDD (Gherkin + Playwright) → TDD; CI en GitHub Actions; despliegue en Firebase Hosting.
- **MCP:** el servidor MCP de Dart durante el desarrollo. Como extra, se puede construir un MCP propio que exponga la consulta de disponibilidad.
- **Bloque avanzado:** *Skill propio*. El proyecto ya tiene skills para SDD, BDD, TDD, features limpias y contenido del lodge; se documentará la evidencia de que se activan y mejoran el resultado.

## 5. Restricciones

- **Costo cero:** se usan solo planes gratuitos (Firebase Spark, GitHub Actions).
- **Sin datos personales reales:** en el desarrollo y la demo, las reservas usan datos ficticios.
- **Sin contenido inventado:** los nombres de las cabañas, precios, fotos y datos de contacto los aporta la familia. Mientras tanto se usan marcadores de posición marcados como `PENDIENTE`.

## 6. Criterio de éxito

En la demo, un visitante reserva una cabaña de principio a fin, la familia la aprueba desde el panel y esas fechas aparecen como ocupadas. Todo ocurre en el sitio desplegado y con el CI en verde.
