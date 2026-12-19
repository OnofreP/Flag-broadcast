// Datos del equipo que esta participando en el partido.
class EquipoPartido {
  final int id;
  final String nombre;
  final String abreviatura;
  final String colorPrimario;
  final String colorSecundario;

  const EquipoPartido({
    required this.id,
    required this.nombre,
    required this.abreviatura,
    required this.colorPrimario,
    required this.colorSecundario,
  });

  factory EquipoPartido.fromJson(Map<String, dynamic> json) {
    return EquipoPartido(
      id: json['id'] as int,
      nombre: json['nombre'] as String,
      abreviatura: json['abreviatura'] as String,
      colorPrimario: json['color_primario'] as String,
      colorSecundario: json['color_secundario'] as String,
    );
  }
}
