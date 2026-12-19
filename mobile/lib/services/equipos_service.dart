import '../core/network/api_client.dart';
import '../models/equipo.dart';
import '../models/equipo_datos.dart';
import '../models/jugador.dart';
import '../models/jugador_datos.dart';

// Comunicacion con el modulo de equipos.
class EquiposService {
  final ApiClient _api = ApiClient();

  // Obtenemos todos los equipos registrados.
  Future<List<Equipo>> obtenerEquipos() async {
    final respuesta = await _api.get('/api/equipos');

    return (respuesta as List<dynamic>)
        .map((equipo) => Equipo.fromJson(equipo as Map<String, dynamic>))
        .toList();
  }

  // Registramos un nuevo equipo.
  Future<void> registrarEquipo(EquipoDatos datos) async {
    await _api.post('/api/equipos', datos.toJson());
  }

  // Actualizamos un equipo existente.
  Future<void> actualizarEquipo(int equipoId, EquipoDatos datos) async {
    await _api.put('/api/equipos/$equipoId', datos.toJson());
  }

  // Obtenemos los jugadores de un equipo.
  Future<List<Jugador>> obtenerJugadores(int equipoId) async {
    final respuesta = await _api.get('/api/equipos/$equipoId/jugadores');

    return (respuesta as List<dynamic>)
        .map((jugador) => Jugador.fromJson(jugador as Map<String, dynamic>))
        .toList();
  }

  // Registramos un jugador dentro de su equipo.
  Future<void> registrarJugador(int equipoId, JugadorDatos datos) async {
    await _api.post('/api/equipos/$equipoId/jugadores', datos.toJson());
  }

  // Actualizamos los datos del jugador.
  Future<void> actualizarJugador(
    int equipoId,
    int jugadorId,
    JugadorDatos datos,
  ) async {
    await _api.put(
      '/api/equipos/$equipoId/jugadores/$jugadorId',
      datos.toJson(),
    );
  }

  // Cambiamos su estado sin eliminar el registro.
  Future<void> cambiarEstadoJugador(
    int equipoId,
    int jugadorId,
    bool activo,
  ) async {
    await _api.patch('/api/equipos/$equipoId/jugadores/$jugadorId/estado', {
      'activo': activo,
    });
  }
}
