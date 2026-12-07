# language: es
# Spec: specs/004-reserva/spec.md (Aprobada)
# Datos de prueba (Firebase Emulator): mismos que disponibilidad.feature; "hoy" es 2027-01-05.
# Solo datos ficticios.
# Capacidad de la Casa del Árbol: 4 huéspedes (content/cabanas.json).
@emulador
Característica: Solicitud de reserva
  Como huésped
  quiero enviar mi solicitud con mis datos de contacto
  para que la familia me confirme la reserva

  Antecedentes:
    Dado que hoy es "2027-01-05"
    Y que abro la página "/reservar?cabana=casa-del-arbol&llegada=2027-01-20&salida=2027-01-25"

  # Criterio 1
  Escenario: Veo el resumen y el formulario
    Entonces veo el texto "Casa del Árbol"
    Y veo el texto "5 noches: del 20/01/2027 al 25/01/2027"
    Y veo el texto "$405 por 5 noches"
    Y veo los campos "Nombre", "Correo electrónico", "Teléfono", "Número de huéspedes" y "Mensaje (opcional)"

  # Criterio 2
  Escenario: Intento enviar con campos obligatorios vacíos
    Cuando hago clic en el botón "Enviar solicitud"
    Entonces veo el error "Escribe tu nombre" junto al campo "Nombre"
    Y veo el error "Escribe un correo o un teléfono" junto al campo "Correo electrónico"
    Y el foco está en el campo "Nombre"
    Y no se creó ninguna solicitud

  # Criterio 3
  Escenario: Escribo un correo inválido
    Cuando escribo "ana.ficticia@" en el campo "Correo electrónico"
    Y hago clic en el botón "Enviar solicitud"
    Entonces veo el error "Escribe un correo válido" junto al campo "Correo electrónico"

  # Criterio 4
  Escenario: Pido más huéspedes que la capacidad
    Cuando escribo "99" en el campo "Número de huéspedes"
    Y hago clic en el botón "Enviar solicitud"
    Entonces veo el error "Esta cabaña admite hasta 4 huéspedes" junto al campo "Número de huéspedes"

  # Criterio 5
  Escenario: Envío una solicitud válida
    Cuando completo el formulario con datos ficticios válidos
    Y hago clic en el botón "Enviar solicitud"
    Entonces veo el texto "¡Solicitud enviada!"
    Y veo el texto "La familia revisará tu solicitud y te contactará"
    Y existe 1 solicitud "pendiente" para "casa-del-arbol" del "2027-01-20" al "2027-01-25"

  # Criterio 6
  Escenario: El doble clic no duplica la solicitud
    Cuando completo el formulario con datos ficticios válidos
    Y hago doble clic en el botón "Enviar solicitud"
    Entonces existe 1 solicitud "pendiente" para "casa-del-arbol" del "2027-01-20" al "2027-01-25"

  # Criterio 7
  Escenario: Falla la conexión al enviar
    Dado que el guardado de solicitudes no responde
    Cuando completo el formulario con datos ficticios válidos
    Y hago clic en el botón "Enviar solicitud"
    Entonces veo el texto "No pudimos enviar tu solicitud. Inténtalo de nuevo"
    Y el campo "Nombre" conserva lo que escribí

  # Criterio 8
  Escenario: Las fechas se ocuparon mientras llenaba el formulario
    Dado que las noches del "2027-01-20" al "2027-01-25" se ocupan en "casa-del-arbol"
    Cuando completo el formulario con datos ficticios válidos
    Y hago clic en el botón "Enviar solicitud"
    Entonces veo el texto "Esas fechas ya no están disponibles"
    Y veo el enlace "Elegir otras fechas"

  # Criterio 9
  Esquema del escenario: Llego sin cabaña o con fechas inválidas
    Dado que abro la página "<url>"
    Entonces veo el texto "Elige primero una cabaña y tus fechas"
    Y veo el enlace "Cabañas"

    Ejemplos:
      | url                                                                    |
      | /reservar                                                              |
      | /reservar?cabana=casa-del-arbol&llegada=2027-01-25&salida=2027-01-20   |
      | /reservar?cabana=casa-del-arbol&llegada=2027-01-01&salida=2027-01-06   |
      | /reservar?cabana=casa-del-arbol&llegada=2027-01-20&salida=2027-01-22   |
