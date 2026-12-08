# language: es
# Spec: specs/009-pulido-visual/spec.md (Aprobada)
# Solo cambios de estilo: el resto de los escenarios (001–008) garantiza que
# nada funcional cambió. Aquí se revisan accesibilidad y celular en las páginas
# que la spec 006 no cubría.
Característica: Pulido visual
  Como huésped potencial
  quiero un sitio ordenado y profesional
  para confiar en el lodge al reservar

  # Criterio 2
  Esquema del escenario: Sin problemas de accesibilidad automáticos en todas las páginas
    Dado que abro la página "<ruta>"
    Entonces la revisión de accesibilidad no encuentra problemas

    Ejemplos:
      | ruta                                                                 |
      | /cabanas/casa-de-piedra                                              |
      | /reservar?cabana=casa-de-piedra&llegada=2027-01-20&salida=2027-01-25 |
      | /panel                                                               |

  # Criterio 3
  Esquema del escenario: Las páginas se ven bien en un celular
    Dado que uso un celular de 375 px de ancho
    Y que abro la página "<ruta>"
    Entonces la página no tiene desplazamiento horizontal

    Ejemplos:
      | ruta                                                                 |
      | /cabanas/casa-de-piedra                                              |
      | /reservar?cabana=casa-de-piedra&llegada=2027-01-20&salida=2027-01-25 |
      | /panel                                                               |

  # Criterio 4
  Escenario: El calendario con noches ocupadas no tiene problemas de accesibilidad
    Dado que hoy es "2027-01-05"
    Y que abro la página "/cabanas/casa-del-arbol"
    Entonces el día "2027-01-10" aparece como "Ocupada"
    Y la revisión de accesibilidad no encuentra problemas
