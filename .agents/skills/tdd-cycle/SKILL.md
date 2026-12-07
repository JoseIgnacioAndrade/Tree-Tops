---
name: tdd-cycle
description: Aplica Test-Driven Development (rojo → verde → refactor) en Dart/Jaspr con package:test, jaspr_test y mocktail. Úsalo para escribir o cambiar cualquier código de producción en lib/.
---
# Ciclo TDD

## Regla de oro
No escribas código de producción sin un test que falle antes por la razón correcta.

## Orden de adentro hacia afuera
1. **domain**: casos de uso y entidades. Usa `package:test` + `mocktail` para simular repositorios.
2. **data**: modelos (`fromJson`/`toJson`) y repositorios. Prueba con datos de ejemplo de `content/` o fixtures en `test/fixtures/`.
3. **presentation**: componentes con `testComponents` de `jaspr_test` (`tester.pumpComponent(...)`, `find.text(...)`, `find.tag(...)`).
4. Al final, el escenario BDD de la feature debe pasar (`npm run bdd`).

## Por cada tarea de `tasks.md`
1. **Rojo**: escribe un test pequeño. Ejecuta `dart test <archivo>` y confirma que falla. Commit: `test: <qué se espera>`.
2. **Verde**: escribe el código mínimo para que pase. Ejecuta `dart test`. Commit: `feat: <qué hace>`.
3. **Refactor**: mejora nombres y quita duplicación, con los tests siempre en verde. Commit: `refactor: <qué>`.
4. Marca la tarea en `tasks.md`.

## Ejemplo (domain)
```dart
import 'package:mocktail/mocktail.dart';
import 'package:test/test.dart';

class _RepoMock extends Mock implements HabitacionesRepository {}

void main() {
  test('devuelve las habitaciones del repositorio', () async {
    final repo = _RepoMock();
    when(repo.obtenerTodas).thenAnswer((_) async => const []);
    expect(await ObtenerHabitaciones(repo)(), isEmpty);
    verify(repo.obtenerTodas).called(1);
  });
}
```

## Ejemplo (componente)
```dart
import 'package:jaspr_test/jaspr_test.dart';

void main() {
  testComponents('muestra el nombre del lodge', (tester) async {
    tester.pumpComponent(const HeroSection());
    expect(find.text('Tree Tops'), findsOneComponent);
  });
}
```
Si la API de `jaspr_test` difiere en la versión instalada, consulta el skill `jaspr-fundamentals` o https://docs.jaspr.site/dev/testing.

## Prohibido
- Tests que siempre pasan, o `skip` para "arreglar después".
- Simular (mock) la clase que se está probando.
- Borrar o debilitar un test para que el CI pase.
