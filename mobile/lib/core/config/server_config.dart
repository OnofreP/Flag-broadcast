import 'package:shared_preferences/shared_preferences.dart';

class ServerConfig {
  static const String _clave = 'server_url';

  static const String servidorInicial = 'http://127.0.0.1:8010';

  // Obtener la direccion del servidor guardada.
  static Future<String> obtenerServidor() async {
    final preferencias = await SharedPreferences.getInstance();

    return preferencias.getString(_clave) ?? servidorInicial;
  }

  // Guardar la direccion del servidor.
  static Future<void> guardarServidor(String direccion) async {
    final url = direccion.trim().replaceFirst(RegExp(r'/+$'), '');

    final uri = Uri.tryParse(url);

    if (uri == null ||
        !['http', 'https'].contains(uri.scheme) ||
        uri.host.isEmpty ||
        uri.userInfo.isNotEmpty ||
        uri.path.isNotEmpty ||
        uri.hasQuery ||
        uri.hasFragment) {
      throw const FormatException('Direccion del servidor no valida');
    }

    final preferencias = await SharedPreferences.getInstance();

    final guardado = await preferencias.setString(_clave, url);

    if (!guardado) {
      throw StateError('No se pudo guardar el servidor');
    }
  }

  // Restaurar la configuracion inicial.
  static Future<void> restaurarServidor() async {
    final preferencias = await SharedPreferences.getInstance();

    await preferencias.remove(_clave);
  }
}
