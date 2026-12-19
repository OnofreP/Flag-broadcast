import '../core/network/api_client.dart';
import '../models/estado_partido.dart';

// Comunicacion con el modulo deportivo del backend.
class PartidoService {
  final ApiClient _api = ApiClient();

  // Consultamos el marcador y sus movimientos.
  Future<EstadoPartido> obtenerEstado() async {
    final respuesta = await _api.get('/api/partido/estado');

    return EstadoPartido.fromJson(respuesta as Map<String, dynamic>);
  }

  // Registramos una anotacion.
  Future<EstadoPartido> registrarAnotacion({
    required String equipo,
    required String tipo,
  }) async {
    final respuesta = await _api.post('/api/partido/anotaciones', {
      'equipo': equipo,
      'tipo': tipo,
    });

    return EstadoPartido.fromJson(respuesta as Map<String, dynamic>);
  }

  // Anulamos una anotacion existente.
  Future<EstadoPartido> anularAnotacion({
    required int id,
    required String motivo,
  }) async {
    final respuesta = await _api.post('/api/partido/anotaciones/$id/anular', {
      'motivo': motivo,
    });

    return EstadoPartido.fromJson(respuesta as Map<String, dynamic>);
  }

  // Corregimos el marcador cuando sea necesario.
  Future<EstadoPartido> corregirMarcador({
    required String equipo,
    required int puntos,
    required String motivo,
  }) async {
    final respuesta = await _api.post('/api/partido/corregir', {
      'equipo': equipo,
      'puntos': puntos,
      'motivo': motivo,
    });

    return EstadoPartido.fromJson(respuesta as Map<String, dynamic>);
  }
}
