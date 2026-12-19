import 'package:material_ui/material_ui.dart';

import '../core/config/server_config.dart';
import '../services/obs_service.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _direccion = TextEditingController();

  bool _ocupado = true;
  bool _correcto = false;

  String _mensaje = '';

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  @override
  void dispose() {
    _direccion.dispose();
    super.dispose();
  }

  Future<void> _cargar() async {
    try {
      final servidor = await ServerConfig.obtenerServidor();

      if (!mounted) return;

      _direccion.text = servidor;
    } catch (e) {
      if (!mounted) return;

      setState(() => _mensaje = '$e');
    } finally {
      if (mounted) {
        setState(() => _ocupado = false);
      }
    }
  }

  Future<void> _guardar() async {
    if (_ocupado) return;

    setState(() {
      _ocupado = true;
      _mensaje = '';
      _correcto = false;
    });

    bool guardado = false;

    try {
      await ServerConfig.guardarServidor(_direccion.text);

      guardado = true;

      final estado = await ObsService().obtenerEstado();

      if (!mounted) return;

      setState(() {
        _correcto = estado.conectado;

        _mensaje = estado.conectado
            ? 'Servidor guardado. OBS conectado.'
            : 'Servidor guardado. OBS desconectado.';
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _mensaje = guardado
            ? 'Dirección guardada, sin conexión: $e'
            : 'No se pudo guardar: $e';
      });
    } finally {
      if (mounted) {
        setState(() => _ocupado = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          const Text(
            'CONFIGURACIÓN DEL SISTEMA',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 24),

          const Text('Servidor FastAPI'),

          const SizedBox(height: 12),

          TextField(
            controller: _direccion,
            enabled: !_ocupado,
            keyboardType: TextInputType.url,

            decoration: const InputDecoration(
              labelText: 'Dirección del servidor',
              hintText: 'http://192.168.1.100:8010',
              prefixIcon: Icon(Icons.dns_outlined),
            ),
          ),

          const SizedBox(height: 16),

          FilledButton.icon(
            onPressed: _ocupado ? null : _guardar,
            icon: const Icon(Icons.save_outlined),
            label: const Text('Guardar y comprobar conexión'),
          ),

          const SizedBox(height: 16),

          if (_ocupado) const LinearProgressIndicator(),

          if (_mensaje.isNotEmpty)
            Text(
              _mensaje,
              style: TextStyle(
                color: _correcto ? Colors.greenAccent : Colors.orangeAccent,
              ),
            ),

          const SizedBox(height: 24),

          const Divider(),

          const Text(
            'FLAG BROADCAST',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),

          const Text('Version 0.1.0'),
          const Text('Android / Linux'),
        ],
      ),
    );
  }
}
