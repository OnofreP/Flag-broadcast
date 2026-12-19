import 'equipo_partido.dart';

// Informacion del partido que estamos transmitiendo.
class PartidoActivo {
  final int id;
  final String estado;
  final DateTime? fechaInicio;

  final EquipoPartido local;
  final EquipoPartido visitante;

  const PartidoActivo({
    required this.id,
    required this.estado,
    required this.fechaInicio,
    required this.local,
    required this.visitante,
  });

  factory PartidoActivo.fromJson(Map<String, dynamic> json) {
    return PartidoActivo(
      id: json['id'] as int,
      estado: json['estado'] as String,
      fechaInicio: DateTime.tryParse(json['fecha_inicio']?.toString() ?? ''),
      local: EquipoPartido.fromJson(json['local'] as Map<String, dynamic>),
      visitante: EquipoPartido.fromJson(
        json['visitante'] as Map<String, dynamic>,
      ),
    );
  }

  bool get enCurso => estado == 'en_curso';

  // Identificamos el equipo mediante su lado del marcador.
  EquipoPartido obtenerEquipo(String equipo) {
    switch (equipo) {
      case 'local':
        return local;

      case 'visitante':
        return visitante;

      default:
        throw ArgumentError('Equipo invalido: $equipo');
    }
  }
}
