// Representa cada movimiento realizado en el marcador.
class EventoPartido {
  final int id;
  final DateTime fecha;
  final String equipo;
  final String tipo;
  final int puntos;
  final int? referencia;
  final String motivo;

  const EventoPartido({
    required this.id,
    required this.fecha,
    required this.equipo,
    required this.tipo,
    required this.puntos,
    required this.referencia,
    required this.motivo,
  });

  // Convertimos la respuesta del backend.
  factory EventoPartido.fromJson(Map<String, dynamic> json) {
    return EventoPartido(
      id: json['id'] as int,
      fecha: DateTime.parse(json['fecha'] as String),
      equipo: json['equipo'] as String,
      tipo: json['tipo'] as String,
      puntos: json['puntos'] as int,
      referencia: json['referencia'] as int?,
      motivo: json['motivo'] as String,
    );
  }

  // Identificamos el nombre de la anotacion.
  String get nombre {
    switch (tipo) {
      case 'touchdown':
        return 'Touchdown';
      case 'conversion_1':
        return 'Conversion de 1 punto';
      case 'conversion_2':
        return 'Conversion de 2 puntos';
      case 'safety':
        return 'Safety';
      case 'anulacion':
        return 'Anulacion';
      case 'correccion':
        return 'Correccion';
      default:
        return tipo;
    }
  }

  // Identificamos si es una anotacion original.
  bool get esAnotacion {
    return const [
      'touchdown',
      'conversion_1',
      'conversion_2',
      'safety',
    ].contains(tipo);
  }
}
