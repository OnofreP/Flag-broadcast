// Datos que ocupamos para registrar o editar jugadores.
class JugadorDatos {
  final String nombre;
  final int numero;
  final String posicion;

  const JugadorDatos({
    required this.nombre,
    required this.numero,
    required this.posicion,
  });

  Map<String, dynamic> toJson() {
    return {
      'nombre': nombre.trim(),
      'numero': numero,
      'posicion': posicion.trim().toUpperCase(),
    };
  }
}
