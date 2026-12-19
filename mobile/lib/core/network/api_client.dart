import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/server_config.dart';

class ApiException implements Exception {
  final String mensaje;

  const ApiException(this.mensaje);

  @override
  String toString() => mensaje;
}

class ApiClient {
  static const Duration tiempoEspera = Duration(seconds: 5);

  // Construir la direccion completa de la peticion.
  Future<Uri> _crearUri(String ruta) async {
    final servidor = await ServerConfig.obtenerServidor();

    return Uri.parse('$servidor$ruta');
  }

  // Consultar informacion del backend.
  Future<dynamic> get(String ruta) async {
    final uri = await _crearUri(ruta);

    final respuesta = await http.get(uri).timeout(tiempoEspera);

    return _procesarRespuesta(respuesta);
  }

  // Enviar informacion al backend.
  Future<dynamic> post(String ruta, Map<String, dynamic> datos) async {
    final uri = await _crearUri(ruta);

    final respuesta = await http
        .post(
          uri,
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode(datos),
        )
        .timeout(tiempoEspera);

    return _procesarRespuesta(respuesta);
  }

  // Verificar la respuesta del servidor.
  dynamic _procesarRespuesta(http.Response respuesta) {
    final contenido = utf8.decode(respuesta.bodyBytes);

    if (respuesta.statusCode >= 200 && respuesta.statusCode < 300) {
      return contenido.isEmpty ? null : jsonDecode(contenido);
    }

    String mensaje = 'Error HTTP ${respuesta.statusCode}';

    try {
      final datos = jsonDecode(contenido);

      if (datos is Map && datos['detail'] is String) {
        mensaje = datos['detail'];
      }
    } on FormatException {
      // Conservar el mensaje HTTP original.
    }

    throw ApiException(mensaje);
  }

  // Actualizamos los datos completos de un registro.
  Future<dynamic> put(String ruta, Map<String, dynamic> datos) async {
    final uri = await _crearUri(ruta);

    final respuesta = await http
        .put(
          uri,
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode(datos),
        )
        .timeout(const Duration(seconds: 5));

    return _procesarRespuesta(respuesta);
  }

  // Actualizamos solamente una parte del registro.
  Future<dynamic> patch(String ruta, Map<String, dynamic> datos) async {
    final uri = await _crearUri(ruta);

    final respuesta = await http
        .patch(
          uri,
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode(datos),
        )
        .timeout(const Duration(seconds: 5));

    return _procesarRespuesta(respuesta);
  }
}
