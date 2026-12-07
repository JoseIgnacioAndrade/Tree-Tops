# language: es
# Spec: specs/001-home/spec.md (Aprobada)
# @pendiente se quita al empezar el ciclo TDD de la feature (rojo).
@pendiente
Característica: Página de inicio
  Como huésped potencial
  quiero conocer el lodge al entrar a la web
  para decidir si reservo

  Antecedentes:
    Dado que abro la página de inicio

  # Criterio 1
  Escenario: Veo el nombre del lodge
    Entonces veo el título principal "Tree Tops"

  # Criterio 2
  Escenario: Veo la frase principal del lodge
    Entonces veo la frase principal del lodge

  # Criterio 3
  Escenario: Veo una foto principal descriptiva
    Entonces veo una imagen principal con texto alternativo

  # Criterio 4
  Escenario: Puedo ir a reservar
    Cuando hago clic en el enlace "Reservar"
    Entonces estoy en la página "/cabanas"

  # Criterio 5
  Escenario: La página tiene título y descripción para buscadores
    Entonces el título de la pestaña contiene "Tree Tops"
    Y la página tiene una meta description
