# language: es
# Spec: specs/003-disponibilidad/spec.md (Aprobada)
# Datos de prueba (Firebase Emulator): la Casa del Árbol tiene ocupadas
# las noches del 2027-01-10 al 2027-01-14; "hoy" es 2027-01-05.
# @pendiente se quita al empezar el ciclo TDD de la feature (rojo).
@pendiente
Característica: Consulta de disponibilidad
  Como huésped potencial
  quiero ver qué noches están libres en una cabaña
  para elegir fechas antes de pedir la reserva

  Antecedentes:
    Dado que hoy es "2027-01-05"
    Y que abro la página "/cabanas/casa-del-arbol"

  # Criterio 1
  Escenario: Veo las noches ocupadas del mes actual
    Entonces veo el calendario de "enero 2027"
    Y el día "2027-01-10" aparece como "Ocupada"
    Y el día "2027-01-20" no aparece como "Ocupada"

  # Criterio 2
  Escenario: Navego entre meses
    Entonces el botón "Mes anterior" está desactivado
    Cuando hago clic en el botón "Mes siguiente"
    Entonces veo el calendario de "febrero 2027"

  # Criterio 3
  Escenario: No puedo elegir fechas pasadas
    Entonces el día "2027-01-04" no se puede seleccionar

  # Criterio 4
  Escenario: Elijo un rango libre válido
    Cuando selecciono del "2027-01-20" al "2027-01-25"
    Entonces veo el texto "5 noches: del 20/01/2027 al 25/01/2027"
    Y el botón "Continuar con la reserva" está activado

  # Criterio 5
  Escenario: Elijo menos noches que la estadía mínima
    Cuando selecciono del "2027-01-20" al "2027-01-23"
    Entonces veo el texto "La estadía mínima es de 5 noches"
    Y el botón "Continuar con la reserva" está desactivado

  # Criterio 6
  Escenario: Elijo un rango con noches ocupadas
    Cuando selecciono del "2027-01-08" al "2027-01-13"
    Entonces veo el texto "Esas fechas no están disponibles"
    Y el botón "Continuar con la reserva" está desactivado

  # Criterio 7
  Escenario: Continúo a la reserva con mis fechas
    Cuando selecciono del "2027-01-20" al "2027-01-25"
    Y hago clic en el botón "Continuar con la reserva"
    Entonces estoy en la página "/reservar"
    Y la reserva tiene cargada la cabaña "Casa del Árbol" del "20/01/2027" al "25/01/2027"

  # Criterio 8
  Escenario: Falla la carga y reintento
    Dado que la disponibilidad no responde
    Y que abro la página "/cabanas/casa-del-arbol"
    Entonces veo el texto "No pudimos cargar la disponibilidad"
    Cuando la disponibilidad vuelve a responder
    Y hago clic en el botón "Reintentar"
    Entonces veo el calendario de "enero 2027"

  # Criterio 9
  Escenario: Uso el calendario solo con el teclado
    Cuando llevo el foco al calendario con el teclado
    Y elijo con el teclado del "2027-01-20" al "2027-01-25"
    Entonces veo el texto "5 noches: del 20/01/2027 al 25/01/2027"
