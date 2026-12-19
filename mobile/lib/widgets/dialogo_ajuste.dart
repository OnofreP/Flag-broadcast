import 'package:material_ui/material_ui.dart';

// Datos que ocupamos para realizar un ajuste.
class DatosAjuste {
  final String motivo;
  final int? puntos;

  const DatosAjuste({required this.motivo, this.puntos});
}

class DialogoAjuste extends StatefulWidget {
  final String titulo;
  final String descripcion;
  final int? puntosActuales;

  const DialogoAjuste({
    super.key,
    required this.titulo,
    required this.descripcion,
    this.puntosActuales,
  });

  @override
  State<DialogoAjuste> createState() => _DialogoAjusteState();
}

class _DialogoAjusteState extends State<DialogoAjuste> {
  final _formulario = GlobalKey<FormState>();
  final _motivo = TextEditingController();

  late final TextEditingController _puntos;

  @override
  void initState() {
    super.initState();

    _puntos = TextEditingController(
      text: widget.puntosActuales?.toString() ?? '',
    );
  }

  @override
  void dispose() {
    _motivo.dispose();
    _puntos.dispose();
    super.dispose();
  }

  // Verificamos los datos antes de realizar el ajuste.
  void _confirmar() {
    if (!_formulario.currentState!.validate()) return;

    Navigator.of(context).pop(
      DatosAjuste(
        motivo: _motivo.text.trim(),
        puntos: widget.puntosActuales == null
            ? null
            : int.parse(_puntos.text.trim()),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.titulo),
      content: SingleChildScrollView(
        child: Form(
          key: _formulario,
          child: SizedBox(
            width: 380,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(widget.descripcion),
                const SizedBox(height: 16),

                if (widget.puntosActuales != null) ...[
                  TextFormField(
                    controller: _puntos,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Puntaje correcto',
                    ),
                    validator: (valor) {
                      final puntos = int.tryParse(valor?.trim() ?? '');

                      if (puntos == null || puntos < 0 || puntos > 999) {
                        return 'Ingresa un puntaje de 0 a 999';
                      }

                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                ],

                TextFormField(
                  controller: _motivo,
                  maxLines: 3,
                  maxLength: 300,
                  decoration: const InputDecoration(
                    labelText: 'Motivo obligatorio',
                    hintText: 'Describe por que se realiza el ajuste',
                  ),
                  validator: (valor) {
                    if ((valor?.trim().length ?? 0) < 3) {
                      return 'Ingresa un motivo valido';
                    }

                    return null;
                  },
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancelar'),
        ),
        FilledButton(onPressed: _confirmar, child: const Text('Confirmar')),
      ],
    );
  }
}
