import 'package:material_ui/material_ui.dart';

import '../core/utils/colores.dart';

class SelectorColor extends StatelessWidget {
  final String titulo;
  final String seleccionado;
  final ValueChanged<String> onChanged;

  const SelectorColor({
    super.key,
    required this.titulo,
    required this.seleccionado,
    required this.onChanged,
  });

  static const colores = [
    '#174A91',
    '#AC3041',
    '#15803D',
    '#EAB308',
    '#EA580C',
    '#7C3AED',
    '#0891B2',
    '#111827',
    '#64748B',
    '#FFFFFF',
    '#EC4899',
    '#92400E',
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(titulo, style: const TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: colores.map((hexadecimal) {
            final activo = seleccionado.toUpperCase() == hexadecimal;

            final color = colorDesdeHex(hexadecimal);

            return Semantics(
              button: true,
              selected: activo,
              label: 'Color $hexadecimal',
              child: Material(
                color: color,
                borderRadius: BorderRadius.circular(8),
                child: InkWell(
                  borderRadius: BorderRadius.circular(8),
                  onTap: () => onChanged(hexadecimal),
                  child: Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: activo ? Colors.lightBlueAccent : Colors.grey,
                        width: activo ? 3 : 1,
                      ),
                    ),
                    child: activo
                        ? Icon(
                            Icons.check,
                            color: color.computeLuminance() > 0.5
                                ? Colors.black
                                : Colors.white,
                          )
                        : null,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 8),
        Text(seleccionado),
      ],
    );
  }
}
