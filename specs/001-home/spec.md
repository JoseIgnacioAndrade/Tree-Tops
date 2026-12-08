# Spec 001 – Página de inicio

- **Estado:** Aprobada
- **Rama:** `feature/001-home`
- **Ruta(s):** `/`

## Problema / objetivo
Quien entra a la web debe entender en pocos segundos qué es Tree Tops, dónde está y cómo reservar. La página de inicio es la puerta de entrada desde Google, redes sociales y WhatsApp.

## Usuarios
- Huésped potencial nacional
- Huésped potencial extranjero
- Agencias de viaje

## Historias de usuario
- Como huésped potencial quiero ver el nombre y una foto representativa del lodge para saber de inmediato dónde estoy.
- Como huésped potencial quiero leer en una frase qué ofrece el lodge para decidir si sigo mirando.
- Como huésped potencial quiero un botón visible para reservar o consultar disponibilidad.

## Criterios de aceptación
1. **Dado** que abro la página de inicio, **entonces** veo el título principal "Tree Tops".
2. **Dado** que abro la página de inicio, **entonces** veo la frase principal del lodge.
3. **Dado** que abro la página de inicio, **entonces** veo una foto principal con texto alternativo descriptivo.
4. **Dado** que abro la página de inicio, **cuando** hago clic en "Reservar", **entonces** llego al catálogo de cabañas (`/cabanas`, spec 002).
5. **Dado** que abro la página de inicio, **entonces** el título de la pestaña y la meta description son los definidos en la sección SEO.

## Contenido necesario (lo aporta la familia)
- [ ] Frase principal (máx. 12 palabras)
- [ ] Párrafo corto de presentación (2–3 oraciones)
- [ ] Foto principal horizontal (mín. 1920 px de ancho)
- [ ] Ubicación a mostrar (ciudad / provincia)
- [ ] Logo (si existe)

## SEO
- Título de la página: "Tree Tops Lodge – <ubicación>" *(pendiente)*
- Meta description: *(pendiente)*

## Fuera de alcance
- Motor de reservas con pagos
- Versión en inglés (spec 007)
- Catálogo de cabañas (spec 002) y reserva (spec 004). Aquí solo se enlaza.

## Decisiones (antes: preguntas abiertas)
- **Frase principal, párrafo de presentación, ubicación, foto principal y logo:** quedan como `PENDIENTE` en `content/home.json` (con imagen de relleno) hasta que la familia los entregue. La spec no cambia cuando lleguen: solo cambia el contenido.
- **Canal de reservas:** el formulario del sitio (spec 004). WhatsApp queda fuera del MVP.
- **Botón:** dice "Reservar" y lleva a `/cabanas`, porque la reserva empieza al elegir una cabaña.
- **Colores:** se usa una paleta neutra con contraste AA hasta que exista una identidad visual. Logo: `PENDIENTE`.
