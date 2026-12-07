# language: es
# Spec: specs/002-cabanas/spec.md (Aprobada)
# @pendiente se quita al empezar el ciclo TDD de la feature (rojo).
@pendiente
Característica: Catálogo y detalle de las cabañas
  Como huésped potencial
  quiero conocer y comparar las tres cabañas
  para elegir dónde quedarme

  # Criterio 1
  Escenario: El catálogo tiene su título
    Dado que abro la página "/cabanas"
    Entonces veo el título principal "Cabañas"

  # Criterio 2
  Esquema del escenario: Cada cabaña aparece con su foto, capacidad y precio
    Dado que abro la página "/cabanas"
    Entonces veo 3 cabañas
    Y la cabaña "<cabaña>" muestra una foto con texto alternativo
    Y la cabaña "<cabaña>" muestra su capacidad
    Y la cabaña "<cabaña>" muestra el precio "<precio> por 5 noches"

    Ejemplos:
      | cabaña         | precio |
      | Casa del Árbol | $405   |
      | Casa de Piedra | $495   |
      | Cabaña Ilaló   | $350   |

  # Criterio 3
  Escenario: Abro el detalle de una cabaña desde el catálogo
    Dado que abro la página "/cabanas"
    Cuando hago clic en el enlace "Casa de Piedra"
    Entonces estoy en la página "/cabanas/casa-de-piedra"
    Y veo el título principal "Casa de Piedra"

  # Criterio 4
  Escenario: El detalle muestra toda la información de la cabaña
    Dado que abro la página "/cabanas/casa-del-arbol"
    Entonces veo la descripción de la cabaña
    Y veo la capacidad de la cabaña
    Y veo la lista de comodidades
    Y veo el texto "$405 por 5 noches"
    Y veo el texto "Estadía mínima: 5 noches"
    Y todas las fotos tienen texto alternativo

  # Criterio 5
  Escenario: Paso del detalle a la disponibilidad
    Dado que abro la página "/cabanas/cabana-ilalo"
    Cuando hago clic en el enlace "Consultar disponibilidad"
    Entonces veo la sección de disponibilidad

  # Criterio 6
  Escenario: Una cabaña que no existe
    Dado que abro la página "/cabanas/no-existe" aunque no exista
    Entonces veo el texto "Página no encontrada"
    Y veo el enlace "Cabañas"

  # Criterio 7
  Escenario: Cada cabaña tiene su propio título para buscadores
    Dado que abro la página "/cabanas/casa-de-piedra"
    Entonces el título de la pestaña es "Casa de Piedra – Tree Tops Lodge"
    Y la página tiene una meta description

  # Criterio 8
  Escenario: El menú lleva a las cabañas
    Dado que abro la página de inicio
    Entonces veo el enlace "Cabañas" en la navegación
