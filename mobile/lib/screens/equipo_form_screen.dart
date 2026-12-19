import 'package:material_ui/material_ui.dart';

import '../core/theme/app_theme.dart';
import '../core/utils/colores.dart';
import '../models/equipo.dart';
import '../models/equipo_datos.dart';
import '../services/equipos_service.dart';
import '../widgets/selector_color.dart';

class EquipoFormScreen extends StatefulWidget {
  final Equipo? equipo;

  const EquipoFormScreen({super.key, this.equipo});

  @override
  State<EquipoFormScreen> createState() => _EquipoFormScreenState();
}

class _EquipoFormScreenState extends State<EquipoFormScreen> {
  final _formulario = GlobalKey<FormState>();
  final _servicio = EquiposService();

  late final TextEditingController _nombre;
  late final TextEditingController _abreviatura;

  late String _primario;
  late String _secundario;

  bool _guardando = false;
  String? _error;

  bool get _editando => widget.equipo != null;

  @override
  void initState() {
    super.initState();

    final equipo = widget.equipo;

    _nombre = TextEditingController(text: equipo?.nombre ?? '');

    _abreviatura = TextEditingController(text: equipo?.abreviatura ?? '');

    _primario = equipo?.colorPrimario ?? '#174A91';
    _secundario = equipo?.colorSecundario ?? '#FFFFFF';
  }

  @override
  void dispose() {
    _nombre.dispose();
    _abreviatura.dispose();
    super.dispose();
  }

  // Guardamos el equipo despues de validar los datos.
  Future<void> _guardar() async {
    if (_guardando) return;

    if (!_formulario.currentState!.validate()) return;

    setState(() {
      _guardando = true;
      _error = null;
    });

    final datos = EquipoDatos(
      nombre: _nombre.text,
      abreviatura: _abreviatura.text,
      colorPrimario: _primario,
      colorSecundario: _secundario,
    );

    try {
      if (_editando) {
        await _servicio.actualizarEquipo(widget.equipo!.id, datos);
      } else {
        await _servicio.registrarEquipo(datos);
      }

      if (!mounted) return;

      Navigator.of(context).pop(true);
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _error = 'No se pudo confirmar el guardado: $error';
      });
    } finally {
      if (mounted) {
        setState(() => _guardando = false);
      }
    }
  }

  Widget _vistaPrevia() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppTheme.panel,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.borde),
      ),
      child: Column(
        children: [
          const Text('VISTA PREVIA'),
          const SizedBox(height: 24),
          CircleAvatar(
            radius: 48,
            backgroundColor: colorDesdeHex(_primario),
            foregroundColor: colorDesdeHex(_secundario),
            child: Text(
              _abreviatura.text.trim().isEmpty
                  ? 'EQ'
                  : _abreviatura.text.trim().toUpperCase(),
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            _nombre.text.trim().isEmpty ? 'Nuevo equipo' : _nombre.text.trim(),
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text('${widget.equipo?.totalJugadores ?? 0} jugadores'),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: Container(height: 8, color: colorDesdeHex(_primario)),
              ),
              Expanded(
                child: Container(height: 8, color: colorDesdeHex(_secundario)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _campos() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextFormField(
          controller: _nombre,
          maxLength: 80,
          decoration: const InputDecoration(labelText: 'Nombre del equipo'),
          onChanged: (_) => setState(() {}),
          validator: (valor) {
            final nombre = valor?.trim() ?? '';

            if (nombre.length < 2 || nombre.length > 80) {
              return 'Ingresa entre 2 y 80 caracteres';
            }

            return null;
          },
        ),
        const SizedBox(height: 12),
        TextFormField(
          controller: _abreviatura,
          maxLength: 5,
          textCapitalization: TextCapitalization.characters,
          decoration: const InputDecoration(
            labelText: 'Abreviatura',
            hintText: 'Ej. HAL',
          ),
          onChanged: (_) => setState(() {}),
          validator: (valor) {
            final abreviatura = valor?.trim() ?? '';

            if (abreviatura.length < 2 || abreviatura.length > 5) {
              return 'Ingresa entre 2 y 5 caracteres';
            }

            return null;
          },
        ),
        const SizedBox(height: 16),
        SelectorColor(
          titulo: 'Color primario',
          seleccionado: _primario,
          onChanged: (color) {
            setState(() => _primario = color);
          },
        ),
        const SizedBox(height: 24),
        SelectorColor(
          titulo: 'Color secundario',
          seleccionado: _secundario,
          onChanged: (color) {
            setState(() => _secundario = color);
          },
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_guardando,
      child: Scaffold(
        appBar: AppBar(
          title: Text(_editando ? 'EDITAR EQUIPO' : 'REGISTRAR EQUIPO'),
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Form(
              key: _formulario,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  IgnorePointer(
                    ignoring: _guardando,
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        if (constraints.maxWidth >= 650) {
                          return Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(flex: 6, child: _campos()),
                              const SizedBox(width: 24),
                              Expanded(flex: 4, child: _vistaPrevia()),
                            ],
                          );
                        }

                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _campos(),
                            const SizedBox(height: 24),
                            _vistaPrevia(),
                          ],
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 24),
                  if (_error != null)
                    Padding(
                      padding: const EdgeInsets.all(12),
                      child: Text(
                        _error!,
                        style: const TextStyle(color: AppTheme.advertencia),
                      ),
                    ),
                  if (_guardando) const LinearProgressIndicator(),
                  const SizedBox(height: 12),
                  FilledButton.icon(
                    onPressed: _guardando ? null : _guardar,
                    icon: const Icon(Icons.save_outlined),
                    label: Text(_guardando ? 'Guardando...' : 'Guardar equipo'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
