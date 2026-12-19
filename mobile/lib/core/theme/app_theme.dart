import 'package:material_ui/material_ui.dart';

class AppTheme {
  static const Color fondo = Color(0xFF0B111B);
  static const Color panel = Color(0xFF172333);
  static const Color borde = Color(0xFF304158);
  static const Color primario = Color(0xFF3984DD);

  static const Color alAire = Color(0xFFEF4444);
  static const Color conectado = Color(0xFF22C55E);
  static const Color advertencia = Color(0xFFF59E0B);

  static ThemeData get dark {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,

      scaffoldBackgroundColor: fondo,

      colorScheme: ColorScheme.fromSeed(
        seedColor: primario,
        brightness: Brightness.dark,
        surface: panel,
      ),

      appBarTheme: const AppBarTheme(
        backgroundColor: fondo,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
      ),

      dividerColor: borde,

      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: panel,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
      ),

      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(48, 48),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      ),
    );
  }
}
