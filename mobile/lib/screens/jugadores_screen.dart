import 'package:material_ui/material_ui.dart';

import '../core/theme/app_theme.dart';
import '../core/utils/colores.dart';
import '../models/equipo.dart';
import '../models/jugador.dart';
import '../services/equipos_service.dart';
import 'jugador_form_screen.dart';

class JugadoresScreen extends StatefulWidget {
  final Equipo equipo;

  const JugadoresScreen({super.key, required this.equipo});

  @override
  State<JugadoresScreen> createState() => _JugadoresScreenState();
}

class _JugadoresScreenState extends State<JugadoresScreen> {
  final _servicio = EquiposService();

  List<Jugador> _jugadores = [];

  bool _cargando = false;
  bool _operando = false;
  String? _error;

  String _busqueda = '';
  String _filtro = 'todos';

  @override
  void initState() {
    super.initState();
    _consultar();
  }

  Future<void> _consultar() async {
    if (!mounted || _cargando || _operando) return;

    setState(() {
      _cargando = true;
      _error = null;
    });

    try {
      final jugadores = await _servicio.obtenerJugadores(widget.equipo.id);

      if (!mounted) return;

      setState(() => _jugadores = jugadores);
    } catch (error) {
      if (!mounted) return;

      setState(() => _error = error.toString());
    } finally {
      if (mounted) {
        setState(() => _cargando = false);
      }
    }
  }

  List<Jugador> get _filtrados {
    final consulta = _busqueda.trim().toLowerCase();

    return _jugadores.where((jugador) {
      final coincide =
          jugador.nombre.toLowerCase().contains(consulta) ||
          jugador.numero.toString().contains(consulta) ||
          jugador.posicion.toLowerCase().contains(consulta);

      final estado =
          _filtro == 'todos' ||
          (_filtro == 'activos' && jugador.activo) ||
          (_filtro == 'inactivos' && !jugador.activo);

      return coincide && estado;
    }).toList();
  }

  Future<void> _abrirFormulario([Jugador? jugador]) async {
    if (_operando || _cargando) return;

    await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) =>
            JugadorFormScreen(equipo: widget.equipo, jugador: jugador),
      ),
    );

    if (mounted) await _consultar();
  }

  // Cambiamos el estado conservando el historial.
  Future<void> _cambiarEstado(Jugador jugador) async {
    if (_operando || _cargando) return;

    final confirmado = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(jugador.activo ? 'Desactivar jugador' : 'Activar jugador'),
        content: Text(
          'Confirmar cambio de estado de ${jugador.nombre}. '
          'El registro no sera eliminado.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Confirmar'),
          ),
        ],
      ),
    );

    if (!mounted || confirmado != true) return;

    setState(() {
      _operando = true;
      _error = null;
    });

    String? errorOperacion;

    try {
      await _servicio.cambiarEstadoJugador(
        widget.equipo.id,
        jugador.id,
        !jugador.activo,
      );
    } catch (error) {
      errorOperacion = 'No se pudo confirmar el cambio: $error';
    } finally {
      if (mounted) {
        setState(() => _operando = false);
      }
    }

    if (!mounted) return;

    await _consultar();

    if (mounted && errorOperacion != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(errorOperacion)));
    }
  }

  Widget _tarjeta(Jugador jugador) {
    return Card(
      color: AppTheme.panel,
      child: ListTile(
        leading: CircleAvatar(
          radius: 26,
          backgroundColor: colorDesdeHex(widget.equipo.colorPrimario),
          foregroundColor: colorDesdeHex(widget.equipo.colorSecundario),
          child: Text(
            jugador.numero.toString().padLeft(2, '0'),
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
        ),
        title: Text(jugador.nombre),
        subtitle: Text(
          '${jugador.posicion} | '
          '${jugador.activo ? "ACTIVO" : "INACTIVO"}',
        ),
        trailing: PopupMenuButton<String>(
          enabled: !_operando && !_cargando,
          onSelected: (opcion) {
            if (opcion == 'editar') {
              _abrirFormulario(jugador);
            } else {
              _cambiarEstado(jugador);
            }
          },
          itemBuilder: (_) => [
            const PopupMenuItem(value: 'editar', child: Text('Editar jugador')),
            PopupMenuItem(
              value: 'estado',
              child: Text(
                jugador.activo ? 'Desactivar jugador' : 'Activar jugador',
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final jugadores = _filtrados;
    final activos = _jugadores.where((j) => j.activo).length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('PLANTILLA DEPORTIVA'),
        actions: [
          IconButton(
            onPressed: _cargando || _operando ? null : _consultar,
            icon: const Icon(Icons.refresh),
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
                widget.equipo.nombre.toUpperCase(),
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),

              Text(
                '${_jugadores.length} registrados | '
                '$activos activos | '
                '${_jugadores.length - activos} inactivos',
              ),

              const SizedBox(height: 12),

              FilledButton.icon(
                onPressed: _cargando || _operando
                    ? null
                    : () => _abrirFormulario(),
                icon: const Icon(Icons.person_add_outlined),
                label: const Text('Registrar jugador'),
              ),

              const SizedBox(height: 12),

              TextField(
                onChanged: (valor) {
                  setState(() => _busqueda = valor);
                },
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.search),
                  hintText: 'Buscar jugador...',
                ),
              ),

              const SizedBox(height: 8),

              Wrap(
                spacing: 8,
                children: [
                  for (final filtro in ['todos', 'activos', 'inactivos'])
                    ChoiceChip(
                      label: Text(filtro.toUpperCase()),
                      selected: _filtro == filtro,
                      onSelected: (_) {
                        setState(() => _filtro = filtro);
                      },
                    ),
                ],
              ),

              if (_cargando || _operando) const LinearProgressIndicator(),

              if (_error != null)
                Text(
                  _error!,
                  style: const TextStyle(color: AppTheme.advertencia),
                ),

              const SizedBox(height: 8),

              Expanded(
                child: jugadores.isEmpty
                    ? const Center(
                        child: Text('No hay jugadores para mostrar.'),
                      )
                    : ListView.builder(
                        itemCount: jugadores.length,
                        itemBuilder: (_, indice) => _tarjeta(jugadores[indice]),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
