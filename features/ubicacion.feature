# language: es
# Spec: specs/010-ubicacion/spec.md (Aprobada)
Característica: Ubicación de las cabañas
  Como huésped potencial
  quiero ver en qué sector están las cabañas y abrirlo en un mapa
  para calcular cómo llegar antes de reservar

  # Criterios 1 y 2
  Esquema del escenario: El detalle de cada cabaña muestra su ubicación aproximada
    Dado que abro la página "/cabanas/<id>"
    Entonces la sección "Ubicación" muestra "Alangasí, Quito, Ecuador"
    Y la sección "Ubicación" avisa que es una ubicación aproximada
    Y el enlace "Ver en el mapa" abre Google Maps con "Alangasí, Quito, Ecuador" en una pestaña nueva

    Ejemplos:
      | id             |
      | casa-del-arbol |
      | casa-de-piedra |
      | cabana-ilalo   |

  # Criterio 3
  Escenario: Las tarjetas del catálogo muestran el sector
    Dado que abro la página "/cabanas"
    Entonces la tarjeta de "Casa del Árbol" muestra "Alangasí, Quito"
    Y la tarjeta de "Casa de Piedra" muestra "Alangasí, Quito"
    Y la tarjeta de "Cabaña Ilaló" muestra "Alangasí, Quito"

  # Criterio 5
  Escenario: La página de cabañas tiene descripción para buscadores
    Dado que abro la página "/cabanas"
    Entonces la descripción para buscadores menciona "Alangasí"
