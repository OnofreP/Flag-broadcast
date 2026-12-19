import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../core/theme/app_theme.dart';
import '../models/estado_obs.dart';
import '../models/camara.dart';
import '../services/obs_service.dart';
import '../widgets/marcador_panel.dart';

class ProductionScreen extends StatefulWidget {
  const ProductionScreen({super.key});

  @override
  State<ProductionScreen> createState() => _ProductionScreenState();
}

class _ProductionScreenState extends State<ProductionScreen> {
  final ObsService _servicio = ObsService();

  EstadoObs? _estado;
  Timer? _temporizador;

  bool _consultando = false;
  bool _cambiando = false;

  String _error = '';

  @override
  void initState() {
    super.initState();

    _actualizar();

    // Consultar el estado de OBS cada dos segundos.
    _temporizador = Timer.periodic(
      const Duration(seconds: 2),
      (_) => _actualizar(),
    );
  }

  @override
  void dispose() {
    _temporizador?.cancel();
    super.dispose();
  }

  // Obtener el estado real de OBS.
  Future<void> _actualizar() async {
    if (!mounted || _consultando || _cambiando) return;

    setState(() => _consultando = true);

    try {
      final estado = await _servicio.obtenerEstado();

      if (!mounted) return;

      setState(() {
        _estado = estado;
        _error = '';
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _estado = null;
        _error = 'No se pudo consultar OBS: $e';
      });
    } finally {
      if (mounted) {
        setState(() => _consultando = false);
      }
    }
  }

  // Cambiar directamente a la camara seleccionada.
  Future<void> _seleccionarCamara(Camara camara) async {
    if (_cambiando ||
        _consultando ||
        _estado?.conectado != true ||
        !camara.disponible ||
        camara.alAire) {
      return;
    }

    setState(() {
      _cambiando = true;
      _error = '';
    });

    try {
      await _servicio.cambiarCamara(camara.numero);

      final estado = await _servicio.obtenerEstado();

      if (!mounted) return;

      setState(() {
        _estado = estado;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _estado = null;
        _error = 'No se pudo confirmar el cambio: $e';
      });
    } finally {
      if (mounted) {
        setState(() => _cambiando = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final horizontal = constraints.maxWidth >= 720;

        if (horizontal) {
          return Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 5,
                  child: SingleChildScrollView(child: _panelCamaras()),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  flex: 5,
                  child: SingleChildScrollView(child: MarcadorPanel()),
                ),
              ],
            ),
          );
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _panelCamaras(),
              const SizedBox(height: 16),
              const MarcadorPanel(),
            ],
          ),
        );
      },
    );
  }

  // Panel encargado del control de las camaras.
  Widget _panelCamaras() {
    final conectado = _estado?.conectado ?? false;
    final camaras = _estado?.camaras ?? <Camara>[];

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.panel,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.borde),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          Row(
            children: [
              const Text(
                'REALIZACIÓN',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),

              const Spacer(),

              Icon(
                Icons.circle,
                size: 12,
                color: conectado ? AppTheme.conectado : AppTheme.alAire,
              ),

              const SizedBox(width: 8),

              Text(conectado ? 'OBS ONLINE' : 'OBS OFFLINE'),

              IconButton(
                onPressed: _consultando || _cambiando ? null : _actualizar,
                icon: const Icon(Icons.refresh),
              ),
            ],
          ),

          if (_error.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(
                _error,
                style: const TextStyle(color: Colors.redAccent),
              ),
            ),

          if (_consultando && _estado == null) const LinearProgressIndicator(),

          const SizedBox(height: 12),

          // Mostrar la escena que realmente esta al aire.
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),

            decoration: BoxDecoration(
              color: AppTheme.panel,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppTheme.borde),
            ),

            child: Column(
              children: [
                Text(
                  conectado ? 'PROGRAM - AL AIRE' : 'SIN CONEXIÓN',
                  style: TextStyle(
                    color: conectado ? AppTheme.alAire : Colors.grey,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 20),

                const Icon(Icons.videocam_outlined, size: 56),

                const SizedBox(height: 12),

                Text(
                  _estado?.escenaActiva ?? 'SIN SEÑAL',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                  ),
                ),

                const SizedBox(height: 8),

                const Text(
                  'ESTADO DE ESCENA · SIN VIDEO',
                  style: TextStyle(color: Colors.grey, fontSize: 11),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          const Text(
            'SELECTOR DE CÁMARAS',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.blueGrey,
            ),
          ),

          const SizedBox(height: 12),

          if (camaras.isEmpty) const Text('No hay cámaras disponibles.'),

          // Adaptar las tarjetas al espacio disponible.
          LayoutBuilder(
            builder: (context, constraints) {
              final columnas = constraints.maxWidth >= 480 ? 3 : 2;

              final ancho =
                  (constraints.maxWidth - ((columnas - 1) * 12)) / columnas;

              return Wrap(
                spacing: 12,
                runSpacing: 12,

                children: camaras.map((camara) {
                  return SizedBox(width: ancho, child: _tarjetaCamara(camara));
                }).toList(),
              );
            },
          ),

          if (_cambiando)
            const Padding(
              padding: EdgeInsets.only(top: 16),
              child: LinearProgressIndicator(),
            ),

          const SizedBox(height: 16),

          const Text(
            'Sincronización automática cada 2 segundos',
            style: TextStyle(color: Colors.grey, fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _tarjetaCamara(Camara camara) {
    final habilitada =
        !_cambiando &&
        !_consultando &&
        (_estado?.conectado ?? false) &&
        camara.disponible &&
        !camara.alAire;

    final color = camara.alAire ? AppTheme.alAire : AppTheme.borde;

    return Material(
      color: camara.alAire ? const Color(0xFF49202A) : AppTheme.panel,

      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(color: color),
      ),

      clipBehavior: Clip.antiAlias,

      child: InkWell(
        onTap: habilitada ? () => _seleccionarCamara(camara) : null,

        child: Padding(
          padding: const EdgeInsets.all(18),

          child: Column(
            children: [
              Icon(
                Icons.videocam,
                size: 36,
                color: camara.alAire ? AppTheme.alAire : AppTheme.primario,
              ),

              const SizedBox(height: 12),

              Text(
                'CAM ${camara.numero}',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 6),

              Text(
                camara.alAire
                    ? 'AL AIRE'
                    : camara.disponible
                    ? 'DISPONIBLE'
                    : 'NO DISPONIBLE',

                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: camara.alAire
                      ? AppTheme.alAire
                      : camara.disponible
                      ? AppTheme.conectado
                      : Colors.grey,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
