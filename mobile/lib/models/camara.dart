class Camara {
  final int numero;
  final String escena;
  final bool disponible;
  final bool alAire;

  const Camara({
    required this.numero,
    required this.escena,
    required this.disponible,
    required this.alAire,
  });

  factory Camara.fromJson(Map<String, dynamic> json) {
    return Camara(
      numero: json['numero'] as int,
      escena: json['escena'] as String,
      disponible: json['disponible'] as bool,
      alAire: json['al_aire'] as bool,
    );
  }
}
