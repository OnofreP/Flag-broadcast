import 'package:material_ui/material_ui.dart';

import '../core/theme/app_theme.dart';
import '../models/estado_partido.dart';
import '../models/evento_partido.dart';
import '../services/partido_service.dart';

class HistorialScreen extends StatefulWidget {
  const HistorialScreen({super.key});

  @override
  State<HistorialScreen> createState() => _HistorialScreenState();
}

class _HistorialScreenState extends State<HistorialScreen> {
  final PartidoService _servicio = PartidoService();

  EstadoPartido? _estado;

  bool _cargando = false;
  String? _error;

  String _equipo = 'todos';
  String _tipo = 'todos';

  @override
  void initState() {
    super.initState();
    _consultar();
  }

  // Obtenemos los movimientos registrados en el backend.
  Future<void> _consultar() async {
    if (!mounted || _cargando) return;

    setState(() {
      _cargando = true;
      _error = null;
    });

    try {
      final estado = await _servicio.obtenerEstado();

      if (!mounted) return;

      setState(() => _estado = estado);
    } catch (error) {
      if (!mounted) return;

      setState(() => _error = error.toString());
    } finally {
      if (mounted) {
        setState(() => _cargando = false);
      }
    }
  }

  // Filtramos los movimientos sin modificar los datos.
  List<EventoPartido> get _eventos {
    final eventos = _estado?.eventos ?? [];

    return eventos.where((evento) {
      final coincideEquipo = _equipo == 'todos' || evento.equipo == _equipo;

      final coincideTipo =
          _tipo == 'todos' ||
          (_tipo == 'anotaciones' && evento.esAnotacion) ||
          evento.tipo == _tipo;

      return coincideEquipo && coincideTipo;
    }).toList();
  }

  String _fecha(DateTime fecha) {
    final local = fecha.toLocal();

    String dos(int numero) => numero.toString().padLeft(2, '0');

    return '${dos(local.day)}/${dos(local.month)}/${local.year}'
        ' - ${dos(local.hour)}:${dos(local.minute)}:'
        '${dos(local.second)}';
  }

  Widget _tarjeta(EventoPartido evento) {
    final anulado = _estado?.estaAnulado(evento.id) ?? false;

    final color = evento.puntos < 0 ? AppTheme.alAire : AppTheme.conectado;

    return Card(
      color: AppTheme.panel,
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: evento.equipo == 'local'
              ? const Color(0xFF174A91)
              : const Color(0xFFAC3041),
          child: Text(
            evento.equipo == 'local' ? 'L' : 'V',
            style: const TextStyle(color: Colors.white),
          ),
        ),
        title: Text(
          anulado ? '${evento.nombre} - ANULADO' : evento.nombre,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            decoration: anulado ? TextDecoration.lineThrough : null,
          ),
        ),
        subtitle: Text(
          '${evento.equipo.toUpperCase()}\n'
          '${_fecha(evento.fecha)}\n'
          '${evento.motivo}\n'
          'Evento #${evento.id}'
          '${evento.referencia != null ? ' | Referencia #${evento.referencia}' : ''}',
        ),
        isThreeLine: true,
        trailing: Text(
          evento.puntos > 0 ? '+${evento.puntos}' : '${evento.puntos}',
          style: TextStyle(
            color: color,
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final eventos = _eventos;

    return Scaffold(
      appBar: AppBar(
        title: const Text('HISTORIAL DEPORTIVO'),
        actions: [
          IconButton(
            onPressed: _cargando ? null : _consultar,
            icon: const Icon(Icons.refresh),
            tooltip: 'Actualizar historial',
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'MARCADOR: ${_estado?.local ?? "--"}'
                ' - ${_estado?.visitante ?? "--"}',
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),

              // Filtros para localizar movimientos.
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  SizedBox(
                    width: 200,
                    child: DropdownButtonFormField<String>(
                      initialValue: _equipo,
                      decoration: const InputDecoration(labelText: 'Equipo'),
                      items: const [
                        DropdownMenuItem(value: 'todos', child: Text('Todos')),
                        DropdownMenuItem(value: 'local', child: Text('Local')),
                        DropdownMenuItem(
                          value: 'visitante',
                          child: Text('Visitante'),
                        ),
                      ],
                      onChanged: (valor) {
                        if (valor != null) {
                          setState(() => _equipo = valor);
                        }
                      },
                    ),
                  ),
                  SizedBox(
                    width: 200,
                    child: DropdownButtonFormField<String>(
                      initialValue: _tipo,
                      decoration: const InputDecoration(
                        labelText: 'Movimiento',
                      ),
                      items: const [
                        DropdownMenuItem(value: 'todos', child: Text('Todos')),
                        DropdownMenuItem(
                          value: 'anotaciones',
                          child: Text('Anotaciones'),
                        ),
                        DropdownMenuItem(
                          value: 'anulacion',
                          child: Text('Anulaciones'),
                        ),
                        DropdownMenuItem(
                          value: 'correccion',
                          child: Text('Correcciones'),
                        ),
                      ],
                      onChanged: (valor) {
                        if (valor != null) {
                          setState(() => _tipo = valor);
                        }
                      },
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              if (_cargando) const LinearProgressIndicator(),

              if (_error != null)
                Text(
                  _error!,
                  style: const TextStyle(color: AppTheme.advertencia),
                ),

              Text('${eventos.length} movimientos encontrados'),

              const SizedBox(height: 8),

              Expanded(
                child: eventos.isEmpty
                    ? const Center(
                        child: Text('No hay movimientos para mostrar.'),
                      )
                    : ListView.builder(
                        itemCount: eventos.length,
                        itemBuilder: (context, indice) =>
                            _tarjeta(eventos[indice]),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
