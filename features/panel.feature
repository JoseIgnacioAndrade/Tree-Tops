# language: es
# Spec: specs/005-panel/spec.md (Aprobada)
# Datos de prueba (Firebase Emulator, solo ficticios):
#   - cuenta de la familia "familia@ejemplo.test" (en admins/)
#   - cuenta sin acceso "visitante@ejemplo.test" (no está en admins/)
#   - Casa del Árbol: aprobada del 2027-01-10 al 2027-01-15
#   - Solicitudes pendientes: "Huésped Uno" (Casa de Piedra, 2027-02-01 → 2027-02-06)
#                             "Huésped Dos" (Casa del Árbol, 2027-01-12 → 2027-01-17, se solapa)
# "Hoy" es fijo (como en la 003 y la 004) para que el calendario no dependa de la fecha real.
@emulador @panel
Característica: Panel de la familia
  Como familia
  quiero revisar las solicitudes en un panel privado
  para aprobarlas o rechazarlas sin aceptar dos reservas en las mismas noches

  Antecedentes:
    Dado que hoy es "2027-01-05"

  # Criterio 1
  Escenario: Sin sesión no veo solicitudes
    Dado que abro la página "/panel"
    Entonces veo el formulario "Iniciar sesión"
    Y no veo ninguna solicitud

  # Criterio 2
  Escenario: Credenciales incorrectas
    Dado que abro la página "/panel"
    Cuando inicio sesión con "familia@ejemplo.test" y una contraseña incorrecta
    Entonces veo el texto "Correo o contraseña incorrectos"

  # Criterio 3
  Escenario: Una cuenta que no es de la familia
    Dado que abro la página "/panel"
    Cuando inicio sesión como "visitante@ejemplo.test"
    Entonces veo el texto "No tienes acceso a este panel"
    Y no veo ninguna solicitud

  # Criterio 4
  Escenario: Veo las pendientes ordenadas por llegada
    Dado que inicié sesión como familia
    Entonces veo 2 solicitudes pendientes
    Y la primera solicitud es de "Huésped Dos"
    Y cada solicitud muestra cabaña, fechas, noches, huéspedes, nombre, contacto y mensaje

  # Criterio 5
  Escenario: Cancelo la confirmación y nada cambia
    Dado que inicié sesión como familia
    Cuando pulso "Aprobar" en la solicitud de "Huésped Uno"
    Entonces se me pide confirmar "¿Aprobar la reserva de Huésped Uno en Casa de Piedra del 01/02/2027 al 06/02/2027?"
    Cuando cancelo la confirmación
    Entonces veo 2 solicitudes pendientes

  # Criterio 6
  Escenario: Apruebo una solicitud y sus noches quedan ocupadas
    Dado que inicié sesión como familia
    Cuando pulso "Aprobar" en la solicitud de "Huésped Uno"
    Y acepto la confirmación
    Entonces la solicitud de "Huésped Uno" aparece en "Aprobadas"
    Y en "/cabanas/casa-de-piedra" el día "2027-02-01" aparece como "Ocupada"

  # Criterio 7
  Escenario: No puedo aprobar una solicitud que se solapa
    Dado que inicié sesión como familia
    Cuando pulso "Aprobar" en la solicitud de "Huésped Dos"
    Y acepto la confirmación
    Entonces veo un texto que empieza con "No se puede aprobar:"
    Y la solicitud de "Huésped Dos" sigue en las pendientes
    Y en "/cabanas/casa-del-arbol" el día "2027-01-16" no aparece como "Ocupada"

  # Criterio 8
  Escenario: Rechazo una solicitud
    Dado que inicié sesión como familia
    Cuando pulso "Rechazar" en la solicitud de "Huésped Uno"
    Y acepto la confirmación
    Entonces la solicitud de "Huésped Uno" aparece en "Rechazadas"

  # Criterio 9
  Escenario: Cierro sesión
    Dado que inicié sesión como familia
    Cuando hago clic en el botón "Cerrar sesión"
    Entonces veo el formulario "Iniciar sesión"
    Y no veo ninguna solicitud
