import 'evento_partido.dart';
import 'partido_activo.dart';

// Estado completo del marcador deportivo.
class EstadoPartido {
  final int local;
  final int visitante;

  final PartidoActivo? partido;

  final List<EventoPartido> eventos;
  final Set<int> eventosAnulados;

  const EstadoPartido({
    required this.local,
    required this.visitante,
    required this.eventos,
    this.partido,
    this.eventosAnulados = const {},
  });

  factory EstadoPartido.fromJson(Map<String, dynamic> json) {
    final marcador = json['marcador'] as Map<String, dynamic>;

    final datosPartido = json['partido'];

    return EstadoPartido(
      local: marcador['local'] as int,
      visitante: marcador['visitante'] as int,

      partido: datosPartido == null
          ? null
          : PartidoActivo.fromJson(datosPartido as Map<String, dynamic>),

      eventos: (json['eventos'] as List<dynamic>)
          .map(
            (evento) => EventoPartido.fromJson(evento as Map<String, dynamic>),
          )
          .toList(),

      eventosAnulados: (json['eventos_anulados'] as List<dynamic>? ?? [])
          .map((id) => id as int)
          .toSet(),
    );
  }

  // Verificamos si una anotacion fue anulada.
  bool estaAnulado(int id) {
    return eventosAnulados.contains(id) ||
        eventos.any(
          (evento) => evento.tipo == 'anulacion' && evento.referencia == id,
        );
  }

  int puntosEquipo(String equipo) {
    switch (equipo) {
      case 'local':
        return local;

      case 'visitante':
        return visitante;

      default:
        throw ArgumentError('Equipo invalido: $equipo');
    }
  }

  // Obtenemos el nombre real del equipo.
  String nombreEquipo(String equipo) {
    if (partido != null) {
      return partido!.obtenerEquipo(equipo).nombre;
    }

    return equipo.toUpperCase();
  }
}
