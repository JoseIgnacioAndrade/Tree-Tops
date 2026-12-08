# Evidencias – Tree Tops

## Capturas del sitio (`capturas/`)

Generadas automáticamente con Playwright sobre el sitio construido (`jaspr build`) y Firebase Emulator, con **datos ficticios** (`features/datos/`), con la fecha fija 05/01/2027:

```powershell
jaspr build
npm run capturas
```

| Captura | Qué muestra | Spec |
|---|---|---|
| [01-inicio](capturas/01-inicio.png) | Página de inicio | 001 |
| [02-cabanas](capturas/02-cabanas.png) | Catálogo de las tres cabañas | 002 |
| [03-detalle-calendario](capturas/03-detalle-calendario.png) | Detalle de la Casa del Árbol: noches ocupadas y una estadía de 5 noches seleccionada | 002, 003 |
| [04-reserva-errores](capturas/04-reserva-errores.png) | Formulario de reserva enviado vacío: errores junto a cada campo | 004 |
| [05-reserva-enviada](capturas/05-reserva-enviada.png) | Solicitud enviada | 004 |
| [06-panel-inicio-sesion](capturas/06-panel-inicio-sesion.png) | Inicio de sesión del panel | 005 |
| [07-panel-solicitudes](capturas/07-panel-solicitudes.png) | Solicitudes pendientes, aprobadas y rechazadas (incluye la enviada en la captura 05) | 005 |
| [08-panel-conflicto-overbooking](capturas/08-panel-conflicto-overbooking.png) | Intento de aprobar una solicitud que se solapa: se bloquea y se indican las noches | 005 |

Diseño de la spec 006 (oscuro y elegante). Casa del Árbol y Cabaña Ilaló ya tienen descripción y foto reales; lo marcado `PENDIENTE` (Casa de Piedra, comodidades, frase del lodge) lo completa la familia.

## Calidad

- Tests, reglas y BDD en verde: `.\scripts\verificar.ps1` (y el job `build-test` del CI en cada Pull Request).
- Cobertura: [docs/cobertura.md](../docs/cobertura.md).
- Proceso con IA: [docs/bitacora_ia.md](../docs/bitacora_ia.md).
