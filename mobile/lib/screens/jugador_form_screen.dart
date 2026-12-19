import 'package:material_ui/material_ui.dart';

import '../core/theme/app_theme.dart';
import '../models/equipo.dart';
import '../models/jugador.dart';
import '../models/jugador_datos.dart';
import '../services/equipos_service.dart';

class JugadorFormScreen extends StatefulWidget {
  final Equipo equipo;
  final Jugador? jugador;

  const JugadorFormScreen({super.key, required this.equipo, this.jugador});

  @override
  State<JugadorFormScreen> createState() => _JugadorFormScreenState();
}

class _JugadorFormScreenState extends State<JugadorFormScreen> {
  final _formulario = GlobalKey<FormState>();
  final _servicio = EquiposService();

  late final TextEditingController _nombre;
  late final TextEditingController _numero;
  late final TextEditingController _posicion;

  bool _guardando = false;
  String? _error;

  static const posiciones = [
    'QB',
    'C',
    'WR',
    'RB',
    'R',
    'DB',
    'CB',
    'S',
    'UTIL',
  ];

  @override
  void initState() {
    super.initState();

    final jugador = widget.jugador;

    _nombre = TextEditingController(text: jugador?.nombre ?? '');

    _numero = TextEditingController(text: jugador?.numero.toString() ?? '');

    _posicion = TextEditingController(text: jugador?.posicion ?? '');
  }

  @override
  void dispose() {
    _nombre.dispose();
    _numero.dispose();
    _posicion.dispose();
    super.dispose();
  }

  // Guardamos los datos despues de validarlos.
  Future<void> _guardar() async {
    if (_guardando) return;
    if (!_formulario.currentState!.validate()) return;

    setState(() {
      _guardando = true;
      _error = null;
    });

    final datos = JugadorDatos(
      nombre: _nombre.text,
      numero: int.parse(_numero.text.trim()),
      posicion: _posicion.text,
    );

    try {
      if (widget.jugador == null) {
        await _servicio.registrarJugador(widget.equipo.id, datos);
      } else {
        await _servicio.actualizarJugador(
          widget.equipo.id,
          widget.jugador!.id,
          datos,
        );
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

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_guardando,
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            widget.jugador == null ? 'REGISTRAR JUGADOR' : 'EDITAR JUGADOR',
          ),
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Form(
              key: _formulario,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    widget.equipo.nombre,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 24),

                  TextFormField(
                    controller: _nombre,
                    enabled: !_guardando,
                    maxLength: 100,
                    decoration: const InputDecoration(
                      labelText: 'Nombre del jugador',
                    ),
                    validator: (valor) {
                      final nombre = valor?.trim() ?? '';

                      if (nombre.length < 2 || nombre.length > 100) {
                        return 'Ingresa un nombre valido';
                      }

                      return null;
                    },
                  ),

                  const SizedBox(height: 12),

                  TextFormField(
                    controller: _numero,
                    enabled: !_guardando,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Numero de camiseta',
                    ),
                    validator: (valor) {
                      final numero = int.tryParse(valor?.trim() ?? '');

                      if (numero == null || numero < 0 || numero > 99) {
                        return 'Ingresa un numero de 0 a 99';
                      }

                      return null;
                    },
                  ),

                  const SizedBox(height: 20),

                  const Text(
                    'POSICION DEL JUGADOR',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),

                  const SizedBox(height: 12),

                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: posiciones.map((posicion) {
                      return ChoiceChip(
                        label: Text(posicion),
                        selected: _posicion.text == posicion,
                        onSelected: _guardando
                            ? null
                            : (_) {
                                setState(() {
                                  _posicion.text = posicion;
                                });
                              },
                      );
                    }).toList(),
                  ),

                  const SizedBox(height: 16),

                  TextFormField(
                    controller: _posicion,
                    enabled: !_guardando,
                    maxLength: 20,
                    textCapitalization: TextCapitalization.characters,
                    decoration: const InputDecoration(
                      labelText: 'Posicion',
                      hintText: 'Ej. QB o WR/DB',
                    ),
                    onChanged: (_) => setState(() {}),
                    validator: (valor) {
                      final posicion = valor?.trim() ?? '';

                      if (posicion.isEmpty || posicion.length > 20) {
                        return 'Ingresa una posicion valida';
                      }

                      return null;
                    },
                  ),

                  if (_error != null)
                    Padding(
                      padding: const EdgeInsets.all(12),
                      child: Text(
                        _error!,
                        style: const TextStyle(color: AppTheme.advertencia),
                      ),
                    ),

                  if (_guardando) const LinearProgressIndicator(),

                  const SizedBox(height: 20),

                  FilledButton.icon(
                    onPressed: _guardando ? null : _guardar,
                    icon: const Icon(Icons.save_outlined),
                    label: Text(
                      _guardando ? 'Guardando...' : 'Guardar jugador',
                    ),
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
