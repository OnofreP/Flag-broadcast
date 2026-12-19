import 'camara.dart';

class EstadoObs {
  final bool conectado;
  final String escenaActiva;
  final List<Camara> camaras;

  const EstadoObs({
    required this.conectado,
    required this.escenaActiva,
    required this.camaras,
  });

  factory EstadoObs.fromJson(Map<String, dynamic> json) {
    final lista = json['camaras'] as List;

    return EstadoObs(
      conectado: json['obs_conectado'] as bool,
      escenaActiva: json['escena_activa'] as String? ?? '',
      camaras: lista
          .map((item) => Camara.fromJson(item as Map<String, dynamic>))
          .toList(),
    );
  }
}
