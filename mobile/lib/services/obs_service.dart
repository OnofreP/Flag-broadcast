import '../core/network/api_client.dart';
import '../models/estado_obs.dart';

class ObsService {
  final ApiClient _api = ApiClient();

  // Consultar el estado actual de OBS.
  Future<EstadoObs> obtenerEstado() async {
    final respuesta = await _api.get('/api/estado');

    return EstadoObs.fromJson(respuesta as Map<String, dynamic>);
  }

  // Cambiar directamente a la camara seleccionada.
  Future<void> cambiarCamara(int numero) async {
    await _api.post('/api/realizacion/transicion', {
      'numero': numero,
      'tipo': 'CUT',
      'duracion_ms': 400,
    });
  }
}
