// Datos que ocupamos para registrar o editar un equipo.
class EquipoDatos {
  final String nombre;
  final String abreviatura;
  final String colorPrimario;
  final String colorSecundario;

  const EquipoDatos({
    required this.nombre,
    required this.abreviatura,
    required this.colorPrimario,
    required this.colorSecundario,
  });

  // Preparamos los datos para enviarlos al backend.
  Map<String, dynamic> toJson() {
    return {
      'nombre': nombre.trim(),
      'abreviatura': abreviatura.trim().toUpperCase(),
      'color_primario': colorPrimario.toUpperCase(),
      'color_secundario': colorSecundario.toUpperCase(),
    };
  }
}
