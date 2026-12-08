# language: es
# Spec: specs/008-reservar-airbnb/spec.md (Aprobada)
# El criterio 4 (cabaña sin enlace de Airbnb) se prueba en los tests de Dart:
# las tres cabañas reales tienen enlace.
@emulador
Característica: Reservar en Airbnb desde el calendario
  Como huésped potencial
  quiero pasar a Airbnb con mis fechas ya elegidas
  para terminar la reserva sin volver a buscarlas

  Antecedentes:
    Dado que hoy es "2027-01-05"
    Y que abro la página "/cabanas/casa-del-arbol"

  # Criterio 1
  Escenario: Con un rango válido, el enlace lleva a Airbnb con mis fechas en una pestaña nueva
    Cuando selecciono del "2027-01-20" al "2027-01-25"
    Entonces el enlace "Reservar en Airbnb" abre en una pestaña nueva "https://www.airbnb.com.ec/rooms/49957216?check_in=2027-01-20&check_out=2027-01-25"

  # Criterio 2
  Escenario: También puedo pedir la reserva directamente a la familia
    Cuando selecciono del "2027-01-20" al "2027-01-25"
    Y hago clic en el enlace "o solicitar directamente a la familia"
    Entonces estoy en la página "/reservar"
    Y la reserva tiene cargada la cabaña "Casa del Árbol" del "20/01/2027" al "25/01/2027"

  # Criterio 3
  Escenario: Sin un rango válido no puedo ir a Airbnb
    Entonces el botón "Reservar en Airbnb" está desactivado
    Cuando selecciono del "2027-01-20" al "2027-01-23"
    Entonces el botón "Reservar en Airbnb" está desactivado
    Y no veo el enlace "o solicitar directamente a la familia"
