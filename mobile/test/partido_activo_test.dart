import 'package:flutter_test/flutter_test.dart';
import 'package:flag_broadcast/models/estado_partido.dart';

void main() {
  EstadoPartido crearEstado() {
    return EstadoPartido.fromJson({
      'partido': {
        'id': 1,
        'estado': 'en_curso',
        'fecha_inicio': '2026-12-19T20:33:24+00:00',
        'local': {
          'id': 1,
          'nombre': 'Águilas',
          'abreviatura': 'AGU',
          'color_primario': '#174A91',
          'color_secundario': '#FFFFFF',
        },
        'visitante': {
          'id': 2,
          'nombre': 'Titanes',
          'abreviatura': 'TIT',
          'color_primario': '#AC3041',
          'color_secundario': '#FFFFFF',
        },
      },
      'marcador': {'local': 10, 'visitante': 0},
      'eventos': [],
      'eventos_anulados': [1, 3, 18],
    });
  }

  test('Obtener nombres reales de los equipos', () {
    final estado = crearEstado();

    expect(estado.nombreEquipo('local'), 'Águilas');
    expect(estado.nombreEquipo('visitante'), 'Titanes');
  });

  test('Obtener colores del partido activo', () {
    final partido = crearEstado().partido!;

    expect(partido.local.colorPrimario, '#174A91');
    expect(partido.visitante.colorPrimario, '#AC3041');
  });

  test('Identificar el partido activo', () {
    final partido = crearEstado().partido!;

    expect(partido.id, 1);
    expect(partido.enCurso, isTrue);
    expect(partido.fechaInicio, isNotNull);
  });

  test('Conservar marcador al cargar los equipos', () {
    final estado = crearEstado();

    expect(estado.local, 10);
    expect(estado.visitante, 0);
  });

  test('Identificar anulaciones fuera del historial reciente', () {
    final estado = crearEstado();

    expect(estado.estaAnulado(18), isTrue);
    expect(estado.estaAnulado(20), isFalse);
  });
}
