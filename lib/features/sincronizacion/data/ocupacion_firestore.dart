import '../../../core/data/firestore_rest_client.dart';
import '../../../core/domain/fallos.dart';
import '../../../core/domain/fecha.dart';
import '../../../core/domain/result.dart';
import '../domain/entities/origen_noche.dart';
import '../domain/repositories/ocupacion_repository.dart';

/// `ocupacion/{cabanaId}_{AAAA-MM-DD}` en Firestore, con permisos de
/// administrador (cuenta de servicio o `owner` en el emulador): las reglas no
/// dejan a nadie del sitio escribir noches de Airbnb.
///
/// Una noche de Airbnb guarda solo `{cabanaId, fecha, origen: 'airbnb'}`.
class OcupacionFirestore implements OcupacionRepository {
  const OcupacionFirestore(this._cliente, {this.token});

  final FirestoreRestClient _cliente;

  /// `owner` en el emulador. En producción es `null`: el cliente HTTP ya
  /// agrega el token de la cuenta de servicio.
  final String? token;

  /// Un commit acepta hasta 500 escrituras; se deja margen.
  static const escriturasPorCommit = 400;

  @override
  Future<Result<Map<Fecha, OrigenNoche>>> noches(String cabanaId) async {
    switch (await _cliente.consultar('ocupacion', 'cabanaId', cabanaId, token: token)) {
      case Fallo(:final error):
        return Fallo(error);
      case Exito(valor: final documentos):
        try {
          return Exito({
            for (final campos in documentos.values)
              Fecha.parse(campos['fecha']! as String): campos['origen'] == OrigenNoche.airbnb.name
                  ? OrigenNoche.airbnb
                  : OrigenNoche.web,
          });
        } on Object catch (error) {
          return Fallo(ErrorInesperado('ocupacion de $cabanaId con datos inválidos: $error'));
        }
    }
  }

  @override
  Future<Result<void>> aplicar(String cabanaId, {required Set<Fecha> agregar, required Set<Fecha> quitar}) async {
    final escrituras = <Escritura>[
      for (final noche in agregar)
        CrearDocumento(_ruta(cabanaId, noche), {
          'cabanaId': cabanaId,
          'fecha': '$noche',
          'origen': OrigenNoche.airbnb.name,
        }),
      for (final noche in quitar) EliminarDocumento(_ruta(cabanaId, noche)),
    ];
    for (var i = 0; i < escrituras.length; i += escriturasPorCommit) {
      final lote = escrituras.sublist(i, (i + escriturasPorCommit).clamp(0, escrituras.length));
      if (await _cliente.commit(lote, token: token) case Fallo(:final error)) return Fallo(error);
    }
    return const Exito(null);
  }

  static String _ruta(String cabanaId, Fecha noche) => 'ocupacion/${cabanaId}_$noche';
}
