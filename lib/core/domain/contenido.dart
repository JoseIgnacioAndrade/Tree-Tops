/// Marca que usa `content/` para los textos que la familia todavía no entregó.
const marcaPendiente = 'PENDIENTE';

/// Dice si un texto de `content/` sigue sin completar: vacío o igual a
/// [marcaPendiente] (ignorando espacios). Un texto real que solo *menciona*
/// la palabra no cuenta como pendiente.
bool esPendiente(String texto) {
  final limpio = texto.trim();
  return limpio.isEmpty || limpio == marcaPendiente;
}
