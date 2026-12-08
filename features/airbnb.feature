# language: es
# Spec: specs/007-airbnb/spec.md (Aprobada)
# Airbnb se reemplaza por un servidor local con calendarios iCal ficticios.
# Datos de prueba (Firebase Emulator): la Casa del Árbol ya tiene aprobadas en
# la web las noches del 2027-01-10 al 2027-01-14 (features/datos/ocupacion.json).
@emulador
Característica: Calendarios vinculados con Airbnb
  Como familia
  quiero que las noches ocupadas en Airbnb aparezcan ocupadas en la web
  para no recibir pedidos de fechas que ya no están libres

  Antecedentes:
    Dado que hoy es "2027-01-05"

  # Criterio 1
  Escenario: Las reservas y los bloqueos de Airbnb ocupan esas noches en la web
    Dado que en Airbnb la "Cabaña Ilaló" tiene una reserva del "2027-01-20" al "2027-01-23"
    Y que en Airbnb la "Cabaña Ilaló" tiene un bloqueo del "2027-02-01" al "2027-02-02"
    Cuando se sincronizan los calendarios de Airbnb
    Entonces la sincronización termina bien
    Y en "/cabanas/cabana-ilalo" el día "2027-01-20" aparece como "Ocupada"
    Y en "/cabanas/cabana-ilalo" el día "2027-01-22" aparece como "Ocupada"
    Y en "/cabanas/cabana-ilalo" el día "2027-01-23" no aparece como "Ocupada"
    Y en "/cabanas/cabana-ilalo" el día "2027-02-01" aparece como "Ocupada"

  # Criterio 2
  Escenario: Una reserva cancelada en Airbnb libera sus noches
    Dado que en Airbnb la "Cabaña Ilaló" tiene una reserva del "2027-01-20" al "2027-01-23"
    Y que se sincronizaron los calendarios de Airbnb
    Cuando en Airbnb se cancela la reserva de la "Cabaña Ilaló" del "2027-01-20"
    Y se sincronizan los calendarios de Airbnb
    Entonces la sincronización termina bien
    Y en "/cabanas/cabana-ilalo" el día "2027-01-21" no aparece como "Ocupada"

  # Criterio 3
  Escenario: Las reservas aprobadas en la web no cambian
    Dado que en Airbnb la "Casa del Árbol" tiene una reserva del "2027-01-13" al "2027-01-16"
    Cuando se sincronizan los calendarios de Airbnb
    Entonces la sincronización termina bien
    Y la noche "2027-01-13" de "casa-del-arbol" sigue siendo de la reserva "reserva-ficticia-1"
    Y en "/cabanas/casa-del-arbol" el día "2027-01-10" aparece como "Ocupada"
    Y en "/cabanas/casa-del-arbol" el día "2027-01-15" aparece como "Ocupada"

  # Criterio 4
  Escenario: Si Airbnb falla para una cabaña, sus noches quedan como estaban
    Dado que en Airbnb la "Casa de Piedra" tiene una reserva del "2027-01-20" al "2027-01-22"
    Y que en Airbnb la "Cabaña Ilaló" tiene una reserva del "2027-01-25" al "2027-01-27"
    Y que se sincronizaron los calendarios de Airbnb
    Cuando el calendario de Airbnb de la "Casa de Piedra" no responde
    Y en Airbnb se cancela la reserva de la "Cabaña Ilaló" del "2027-01-25"
    Y se sincronizan los calendarios de Airbnb
    Entonces la sincronización termina con error para "casa-de-piedra" sin mostrar el enlace
    Y en "/cabanas/casa-de-piedra" el día "2027-01-20" aparece como "Ocupada"
    Y en "/cabanas/cabana-ilalo" el día "2027-01-25" no aparece como "Ocupada"

  # Criterio 5
  Escenario: De Airbnb solo se guardan las fechas
    Dado que en Airbnb la "Cabaña Ilaló" tiene una reserva del "2027-01-20" al "2027-01-23"
    Cuando se sincronizan los calendarios de Airbnb
    Entonces las noches de Airbnb guardadas solo tienen cabaña, fecha y origen

  # Criterio 6
  Escenario: El sitio no publica los enlaces de Airbnb
    Entonces ningún archivo del sitio construido contiene "airbnb.com/calendar/ical"
