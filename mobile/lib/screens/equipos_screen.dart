import 'package:material_ui/material_ui.dart';

import '../core/theme/app_theme.dart';
import '../core/utils/colores.dart';
import '../models/equipo.dart';
import '../services/equipos_service.dart';
import 'equipo_form_screen.dart';
import 'jugadores_screen.dart';

class EquiposScreen extends StatefulWidget {
  const EquiposScreen({super.key});

  @override
  State<EquiposScreen> createState() => _EquiposScreenState();
}

class _EquiposScreenState extends State<EquiposScreen> {
  final EquiposService _servicio = EquiposService();

  List<Equipo> _equipos = [];

  bool _cargando = false;
  String? _error;
  String _busqueda = '';

  @override
  void initState() {
    super.initState();
    _consultar();
  }

  // Consultamos los equipos registrados.
  Future<void> _consultar() async {
    if (!mounted || _cargando) return;

    setState(() {
      _cargando = true;
      _error = null;
    });

    try {
      final equipos = await _servicio.obtenerEquipos();

      if (!mounted) return;

      setState(() => _equipos = equipos);
    } catch (error) {
      if (!mounted) return;

      setState(() => _error = error.toString());
    } finally {
      if (mounted) {
        setState(() => _cargando = false);
      }
    }
  }

  // Buscamos por nombre o abreviatura.
  List<Equipo> get _filtrados {
    final consulta = _busqueda.trim().toLowerCase();

    return _equipos.where((equipo) {
      return equipo.nombre.toLowerCase().contains(consulta) ||
          equipo.abreviatura.toLowerCase().contains(consulta);
    }).toList();
  }

  // Abrimos el formulario de registro o edicion.
  Future<void> _abrirFormulario([Equipo? equipo]) async {
    await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => EquipoFormScreen(equipo: equipo)),
    );

    if (!mounted) return;

    await _consultar();
  }

  Future<void> _abrirJugadores(Equipo equipo) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute(builder: (_) => JugadoresScreen(equipo: equipo)),
    );

    if (mounted) await _consultar();
  }

  Widget _tarjeta(Equipo equipo) {
    final primario = colorDesdeHex(equipo.colorPrimario);
    final secundario = colorDesdeHex(equipo.colorSecundario);

    return Container(
      padding: const EdgeInsets.all(16),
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
              CircleAvatar(
                radius: 30,
                backgroundColor: primario,
                foregroundColor: secundario,
                child: Text(
                  equipo.abreviatura,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      equipo.nombre,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(equipo.abreviatura),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              const Icon(Icons.groups_outlined),
              const SizedBox(width: 8),
              Expanded(child: Text('${equipo.totalJugadores} jugadores')),
              Text(
                equipo.activo ? 'ACTIVO' : 'INACTIVO',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: equipo.activo ? AppTheme.conectado : Colors.grey,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(child: Container(height: 6, color: primario)),
              Expanded(child: Container(height: 6, color: secundario)),
            ],
          ),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: _cargando ? null : () => _abrirJugadores(equipo),
            icon: const Icon(Icons.groups_outlined),
            label: const Text('Ver jugadores'),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: () => _abrirFormulario(equipo),
            icon: const Icon(Icons.edit_outlined),
            label: const Text('Editar equipo'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final equipos = _filtrados;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'EQUIPOS',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
              ),
              IconButton(
                onPressed: _cargando ? null : _consultar,
                icon: const Icon(Icons.refresh),
                tooltip: 'Actualizar equipos',
              ),
            ],
          ),
          const SizedBox(height: 8),
          FilledButton.icon(
            onPressed: _cargando ? null : () => _abrirFormulario(),
            icon: const Icon(Icons.add),
            label: const Text('Registrar equipo'),
          ),
          const SizedBox(height: 12),
          Text('${_equipos.length} equipos registrados'),
          const SizedBox(height: 16),
          TextField(
            onChanged: (valor) {
              setState(() => _busqueda = valor);
            },
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.search),
              hintText: 'Buscar equipo...',
            ),
          ),
          const SizedBox(height: 16),
          if (_cargando) const LinearProgressIndicator(),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.all(8),
              child: Text(
                _error!,
                style: const TextStyle(color: AppTheme.advertencia),
              ),
            ),
          if (equipos.isEmpty && !_cargando && _error == null)
            const Padding(
              padding: EdgeInsets.all(24),
              child: Center(child: Text('No se encontraron equipos.')),
            ),
          LayoutBuilder(
            builder: (context, constraints) {
              final columnas = constraints.maxWidth >= 1000
                  ? 3
                  : constraints.maxWidth >= 600
                  ? 2
                  : 1;

              final ancho =
                  (constraints.maxWidth - ((columnas - 1) * 12)) / columnas;

              return Wrap(
                spacing: 12,
                runSpacing: 12,
                children: equipos.map((equipo) {
                  return SizedBox(width: ancho, child: _tarjeta(equipo));
                }).toList(),
              );
            },
          ),
        ],
      ),
    );
  }
}
