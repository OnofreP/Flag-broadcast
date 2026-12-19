import 'evento_partido.dart';

// Estado actual del encuentro.
class EstadoPartido {
  final int local;
  final int visitante;
  final List<EventoPartido> eventos;

  const EstadoPartido({
    required this.local,
    required this.visitante,
    required this.eventos,
  });

  factory EstadoPartido.fromJson(Map<String, dynamic> json) {
    final marcador = json['marcador'] as Map<String, dynamic>;

    final eventos = (json['eventos'] as List<dynamic>)
        .map((evento) => EventoPartido.fromJson(evento as Map<String, dynamic>))
        .toList();

    return EstadoPartido(
      local: marcador['local'] as int,
      visitante: marcador['visitante'] as int,
      eventos: eventos,
    );
  }

  // Consultamos si una anotacion ya fue anulada.
  bool estaAnulado(int id) {
    return eventos.any(
      (evento) => evento.tipo == 'anulacion' && evento.referencia == id,
    );
  }

  // Obtenemos los puntos de un equipo.
  int puntosEquipo(String equipo) {
    if (equipo == 'local') {
      return local;
    }

    if (equipo == 'visitante') {
      return visitante;
    }

    throw ArgumentError('Equipo no valido');
  }
}
