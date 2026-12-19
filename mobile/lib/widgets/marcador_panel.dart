import '../core/utils/colores.dart';

import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../core/theme/app_theme.dart';
import '../models/estado_partido.dart';
import '../services/partido_service.dart';
import '../models/evento_partido.dart';
import 'dialogo_ajuste.dart';
import '../screens/historial_screen.dart';

class MarcadorPanel extends StatefulWidget {
  const MarcadorPanel({super.key});

  @override
  State<MarcadorPanel> createState() => _MarcadorPanelState();
}

class _MarcadorPanelState extends State<MarcadorPanel> {
  final PartidoService _servicio = PartidoService();

  EstadoPartido? _estado;
  Timer? _temporizador;

  bool _consultando = false;
  bool _operando = false;
  String? _error;

  @override
  void initState() {
    super.initState();

    _actualizar();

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

  // Consultamos los puntos reales del servidor.
  Future<void> _actualizar() async {
    if (!mounted || _consultando || _operando) return;

    setState(() => _consultando = true);

    try {
      final estado = await _servicio.obtenerEstado();

      if (!mounted) return;

      setState(() {
        _estado = estado;
        _error = null;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _error = 'No se pudo actualizar el marcador: $error';
      });
    } finally {
      if (mounted) {
        setState(() => _consultando = false);
      }
    }
  }

  // Evitamos ejecutar varias anotaciones al mismo tiempo.
  Future<void> _operacion(Future<EstadoPartido> Function() ejecutar) async {
    if (!mounted || _operando) return;

    if (_consultando) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'El marcador se esta actualizando. Intenta nuevamente.',
          ),
        ),
      );
      return;
    }

    if (_estado == null || _error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Verifica la conexion con el servidor.')),
      );
      return;
    }

    setState(() {
      _operando = true;
      _error = null;
    });

    try {
      final estado = await ejecutar();

      if (!mounted) return;

      setState(() {
        _estado = estado;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _error = 'Operacion no confirmada. Verifica el marcador: $error';
      });
    } finally {
      if (mounted) {
        setState(() {
          _operando = false;
        });

        await _actualizar();
      }
    }
  }

  Future<void> _anotar(String equipo, String tipo) async {
    await _operacion(
      () => _servicio.registrarAnotacion(equipo: equipo, tipo: tipo),
    );
  }

  // Anulamos una anotacion sin eliminar el historial.
  Future<void> _anular(EventoPartido evento) async {
    if (!_habilitado) return;

    final datos = await showDialog<DatosAjuste>(
      context: context,
      builder: (_) => DialogoAjuste(
        titulo: 'Anular anotacion',
        descripcion: 'Se revertira ${evento.nombre} de ${evento.equipo}.',
      ),
    );

    if (!mounted || datos == null) return;

    await _operacion(
      () => _servicio.anularAnotacion(id: evento.id, motivo: datos.motivo),
    );
  }

  // Establecemos el puntaje correcto de un equipo.
  Future<void> _corregir(String equipo) async {
    if (!_habilitado) return;

    final puntos = _estado!.puntosEquipo(equipo);

    final datos = await showDialog<DatosAjuste>(
      context: context,
      builder: (_) => DialogoAjuste(
        titulo: 'Corregir marcador',
        descripcion: 'Ajustar puntaje del equipo $equipo.',
        puntosActuales: puntos,
      ),
    );

    if (!mounted || datos == null) return;

    await _operacion(
      () => _servicio.corregirMarcador(
        equipo: equipo,
        puntos: datos.puntos!,
        motivo: datos.motivo,
      ),
    );
  }

  bool get _habilitado =>
      _estado != null && !_operando && !_consultando && _error == null;

  Widget _botonAnotacion(String equipo, String tipo, String texto) {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton(
        onPressed: _habilitado ? () => _anotar(equipo, tipo) : null,
        child: Text(texto),
      ),
    );
  }

  Widget _equipo({
    required String equipo,
    required String nombre,
    required int? puntos,
    required Color color,
  }) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              children: [
                Text(
                  nombre,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  puntos?.toString().padLeft(2, '0') ?? '--',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 48,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          _botonAnotacion(equipo, 'touchdown', 'TD +6'),
          _botonAnotacion(equipo, 'conversion_1', 'EXTRA +1'),
          _botonAnotacion(equipo, 'conversion_2', 'EXTRA +2'),
          _botonAnotacion(equipo, 'safety', 'SAFETY +2'),
          const SizedBox(height: 4),
          TextButton.icon(
            onPressed: _habilitado ? () => _corregir(equipo) : null,
            icon: const Icon(Icons.edit_outlined, size: 18),
            label: const Text('Corregir'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.panel,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.borde),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(Icons.emoji_events_outlined),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'MARCADOR EN VIVO',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              IconButton(
                onPressed: _operando ? null : _actualizar,
                icon: const Icon(Icons.refresh),
                tooltip: 'Actualizar marcador',
              ),
            ],
          ),
          if (_operando) const LinearProgressIndicator(),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.all(8),
              child: Text(
                _error!,
                style: const TextStyle(color: AppTheme.advertencia),
              ),
            ),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _equipo(
                equipo: 'local',
                nombre: _estado?.partido?.local.nombre.toUpperCase() ?? 'LOCAL',
                puntos: _estado?.local,
                color: colorDesdeHex(
                  _estado?.partido?.local.colorPrimario ?? '#174A91',
                ),
              ),
              const SizedBox(width: 8),
              _equipo(
                equipo: 'visitante',
                nombre:
                    _estado?.partido?.visitante.nombre.toUpperCase() ??
                    'VISITANTE',
                puntos: _estado?.visitante,
                color: colorDesdeHex(
                  _estado?.partido?.visitante.colorPrimario ?? '#AC3041',
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: _estado == null || _operando
                ? null
                : () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const HistorialScreen(),
                      ),
                    );
                  },
            icon: const Icon(Icons.history),
            label: const Text('Ver historial'),
          ),
          const Divider(height: 24),
          const Text(
            'ULTIMAS ANOTACIONES',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          if (_estado == null)
            const Text('Esperando datos del servidor...')
          else if (_estado!.eventos.isEmpty)
            const Text('Todavia no hay anotaciones.')
          else
            ..._estado!.eventos
                .take(5)
                .map(
                  (evento) => ListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      _estado!.estaAnulado(evento.id)
                          ? '${evento.nombre} (ANULADO)'
                          : evento.nombre,
                    ),
                    onTap:
                        _habilitado &&
                            evento.esAnotacion &&
                            !_estado!.estaAnulado(evento.id)
                        ? () => _anular(evento)
                        : null,
                    subtitle: Text(
                      '${_estado!.nombreEquipo(evento.equipo).toUpperCase()} - ${evento.motivo}',
                    ),
                    trailing: Text(
                      evento.puntos > 0
                          ? '+${evento.puntos}'
                          : '${evento.puntos}',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: evento.puntos >= 0
                            ? AppTheme.conectado
                            : AppTheme.alAire,
                      ),
                    ),
                  ),
                ),
        ],
      ),
    );
  }
}
