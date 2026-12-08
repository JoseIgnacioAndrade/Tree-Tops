/// De dónde viene una noche ocupada (spec 007).
enum OrigenNoche {
  /// Reserva aprobada por la familia en el panel (spec 005). La sincronización nunca la toca.
  web,

  /// Reserva o bloqueo del calendario de Airbnb.
  airbnb,
}
