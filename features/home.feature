# language: es
# Spec: specs/001-home/spec.md (Borrador)
# Cuando la spec se apruebe: quitar @pendiente y añadir los criterios 2 y 5
# (dependen del contenido que aporte la familia).
@pendiente
Característica: Página de inicio
  Como huésped potencial
  quiero conocer el lodge al entrar a la web
  para decidir si reservo

  Escenario: Veo el nombre del lodge
    Dado que abro la página de inicio
    Entonces veo el título principal "Tree Tops"

  Escenario: Veo una foto principal descriptiva
    Dado que abro la página de inicio
    Entonces veo una imagen principal con texto alternativo

  Escenario: Puedo ir a reservar
    Dado que abro la página de inicio
    Cuando hago clic en el enlace "Reservar"
    Entonces estoy en la página "/contacto"
