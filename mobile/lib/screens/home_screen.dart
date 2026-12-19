import 'package:material_ui/material_ui.dart';

import 'production_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _seleccion = 0;

  static const _nombres = [
    'Producción',
    'Equipos',
    'Partidos',
    'Gráficos',
    'Sistema',
  ];

  static const _iconos = [
    Icons.movie_creation_outlined,
    Icons.groups_outlined,
    Icons.emoji_events_outlined,
    Icons.layers_outlined,
    Icons.settings_outlined,
  ];

  Widget _pantallaActual() {
    switch (_seleccion) {
      case 0:
        return const ProductionScreen();

      case 4:
        return const SettingsScreen();

      default:
        return Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(_iconos[_seleccion], size: 56),

              const SizedBox(height: 16),

              Text(
                _nombres[_seleccion],
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 8),

              const Text('Módulo en desarrollo'),
            ],
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final horizontal = MediaQuery.sizeOf(context).width >= 650;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'FLAG BROADCAST',
          style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1),
        ),

        actions: const [
          Padding(
            padding: EdgeInsets.all(16),
            child: Center(child: Text('Version 0.1.0')),
          ),
        ],
      ),

      body: SafeArea(
        child: Row(
          children: [
            if (horizontal) ...[
              NavigationRail(
                selectedIndex: _seleccion,

                onDestinationSelected: (indice) {
                  setState(() => _seleccion = indice);
                },

                labelType: NavigationRailLabelType.selected,

                destinations: List.generate(
                  _nombres.length,
                  (i) => NavigationRailDestination(
                    icon: Icon(_iconos[i]),
                    label: Text(_nombres[i]),
                  ),
                ),
              ),

              const VerticalDivider(width: 1),
            ],

            Expanded(child: _pantallaActual()),
          ],
        ),
      ),

      bottomNavigationBar: horizontal
          ? null
          : NavigationBar(
              selectedIndex: _seleccion,

              onDestinationSelected: (indice) {
                setState(() => _seleccion = indice);
              },

              destinations: List.generate(
                _nombres.length,
                (i) => NavigationDestination(
                  icon: Icon(_iconos[i]),
                  label: _nombres[i],
                ),
              ),
            ),
    );
  }
}
