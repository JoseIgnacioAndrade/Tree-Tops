# language: es
# Spec: specs/006-presentacion/spec.md (Aprobada)
Característica: Presentación visual y página de inicio
  Como huésped potencial
  quiero una página de inicio atractiva que muestre el lugar y las cabañas
  para decidir rápido si quiero reservar

  # Criterio 1
  Escenario: La portada presenta el lodge y lleva a reservar
    Dado que abro la página de inicio
    Entonces veo el título principal "Tree Tops"
    Y veo un único título principal
    Y veo la frase principal del lodge
    Y el enlace "Reservar" lleva a "/cabanas"
    Y el enlace "Conocer las cabañas" lleva a "/#nuestras-cabanas"

  # Criterio 2
  Esquema del escenario: El inicio muestra cada cabaña con foto, capacidad y precio
    Dado que abro la página de inicio
    Entonces la sección "Nuestras cabañas" tiene 3 cabañas
    Y la cabaña "<cabaña>" muestra una foto con texto alternativo
    Y la cabaña "<cabaña>" muestra su capacidad
    Y la cabaña "<cabaña>" muestra el precio "<precio> por 5 noches"
    Y el enlace "<cabaña>" lleva a "/cabanas/<id>"

    Ejemplos:
      | cabaña         | id             | precio |
      | Casa del Árbol | casa-del-arbol | $405   |
      | Casa de Piedra | casa-de-piedra | $495   |
      | Cabaña Ilaló   | cabana-ilalo   | $350   |

  # Criterio 3
  Escenario: El inicio muestra los datos rápidos del lodge
    Dado que abro la página de inicio
    Entonces veo el texto "A 35 minutos de Quito"
    Y veo el texto "3 cabañas"
    Y veo el texto "Desde 5 noches"

  # Criterio 4
  Esquema del escenario: Todas las páginas tienen pie de página
    Dado que abro la página "<ruta>"
    Entonces el pie de página tiene los enlaces "Inicio" y "Cabañas"

    Ejemplos:
      | ruta                    |
      | /                       |
      | /cabanas                |
      | /cabanas/casa-del-arbol |

  # Criterio 5
  Escenario: El inicio se ve bien en un celular
    Dado que uso un celular de 375 px de ancho
    Y que abro la página de inicio
    Entonces la página no tiene desplazamiento horizontal
    Y veo el enlace "Cabañas" en la navegación

  # Criterio 6
  Escenario: Se puede navegar con el teclado
    Dado que abro la página de inicio
    Cuando presiono Tab
    Entonces el foco está en un enlace del encabezado y se ve el indicador de foco

  # Criterio 7
  Esquema del escenario: Sin problemas de accesibilidad automáticos
    Dado que abro la página "<ruta>"
    Entonces la revisión de accesibilidad no encuentra problemas

    Ejemplos:
      | ruta                    |
      | /                       |
      | /cabanas                |
      | /cabanas/casa-del-arbol |

  # Criterio 9
  Escenario: La portada muestra las fotos de las cabañas una tras otra y se puede pausar
    Dado que abro la página de inicio
    Entonces la portada tiene 3 fotos con texto alternativo
    Y las fotos de la portada se van turnando
    Cuando marco la casilla "Pausar fotos"
    Entonces las fotos de la portada están en pausa

  # Criterio 10
  Escenario: Con "reducir movimiento" la portada queda fija
    Dado que el usuario prefiere reducir el movimiento
    Y que abro la página de inicio
    Entonces las fotos de la portada están quietas

  # Criterio 11
  Esquema del escenario: El logo del lodge aparece en todas las páginas
    Dado que abro la página "<ruta>"
    Entonces el encabezado muestra el logo con texto alternativo como enlace al inicio
    Y la pestaña usa el logo como ícono

    Ejemplos:
      | ruta                    |
      | /                       |
      | /cabanas                |
      | /cabanas/casa-del-arbol |

  # Criterio 12
  Escenario: En escritorio el texto y las fotos de la portada van lado a lado
    Dado que abro la página de inicio
    Entonces el texto de la portada está a la izquierda de las fotos, sin taparlas

  Escenario: En un celular las fotos de la portada van arriba del texto
    Dado que uso un celular de 375 px de ancho
    Y que abro la página de inicio
    Entonces las fotos de la portada están arriba del texto, sin taparlo
