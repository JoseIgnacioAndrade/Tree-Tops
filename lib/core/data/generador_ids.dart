import 'dart:math';

const _caracteres = 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789';
final _aleatorio = Random.secure();

/// Id de documento de 20 letras y números (como los ids automáticos de
/// Firestore), con un generador criptográficamente seguro: no se puede adivinar.
String generarIdAleatorio() =>
    String.fromCharCodes([for (var i = 0; i < 20; i++) _caracteres.codeUnitAt(_aleatorio.nextInt(_caracteres.length))]);
