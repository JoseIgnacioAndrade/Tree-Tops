---
name: clean-feature
description: Crea el esqueleto de una feature del sitio con Clean Architecture (domain/data/presentation) en Jaspr, con su estructura de tests. Úsalo cuando haya que crear la estructura de código de una feature cuya spec ya está aprobada.
---
# Feature con Clean Architecture (Jaspr)

## Precondición
Existe `specs/NNN-<feature>/spec.md` con `Estado: Aprobada` y un `plan.md`. Si no, detente y usa el skill `sdd-spec`.

## Estructura a crear (`<f>` = nombre en snake_case)
```
lib/features/<f>/domain/entities/
lib/features/<f>/domain/repositories/      # interfaces (abstract interface class)
lib/features/<f>/domain/usecases/          # una clase por caso de uso, con call()
lib/features/<f>/data/models/              # fromJson/toJson, mapean a entidades
lib/features/<f>/data/datasources/         # leen de content/ (u otra fuente)
lib/features/<f>/data/repositories/        # implementan las interfaces de domain
lib/features/<f>/presentation/pages/       # una página por ruta, con Document.head
lib/features/<f>/presentation/components/
test/features/<f>/...                      # misma estructura que lib/
```

## Reglas
- `domain`: Dart puro. Prohibido importar `package:jaspr` o cualquier archivo de `data/` o `presentation/`.
- Entidades inmutables (`final`, constructor `const`, `Equatable`).
- `presentation` recibe los casos de uso por constructor o los obtiene del composition root; nunca instancia datasources.
- Registra las implementaciones solo en `lib/app/di.dart` (`get_it`). Si el archivo no existe, créalo con una función `configurarDependencias()`.
- Registra la ruta nueva en el router de la app (ver el skill `jaspr-fundamentals` para la API actual).
- `@client` solo en componentes interactivos.

## Flujo
No crees implementaciones vacías "para después". Crea las carpetas y deja que cada archivo nazca con el ciclo del skill `tdd-cycle` (primero el test).

## Verificación
`dart format . ; dart analyze ; dart test`
