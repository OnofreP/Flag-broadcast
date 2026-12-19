import 'package:flutter_test/flutter_test.dart';
import 'package:flag_broadcast/models/estado_partido.dart';

void main() {
  final datos = <String, dynamic>{
    'marcador': {'local': 6, 'visitante': 0},
    'eventos': [
      {
        'id': 16,
        'fecha': '2026-12-19T18:50:52.798019+00:00',
        'equipo': 'visitante',
        'tipo': 'anulacion',
        'puntos': -6,
        'referencia': 15,
        'motivo': 'Castigo arbitral',
      },
      {
        'id': 15,
        'fecha': '2026-12-19T18:50:46.031702+00:00',
        'equipo': 'visitante',
        'tipo': 'touchdown',
        'puntos': 6,
        'referencia': null,
        'motivo': 'Anotacion registrada',
      },
      {
        'id': 13,
        'fecha': '2026-12-19T18:50:30.560603+00:00',
        'equipo': 'local',
        'tipo': 'touchdown',
        'puntos': 6,
        'referencia': null,
        'motivo': 'Anotacion registrada',
      },
    ],
  };

  test('Interpretar marcador del backend', () {
    final estado = EstadoPartido.fromJson(datos);

    expect(estado.local, 6);
    expect(estado.visitante, 0);
    expect(estado.eventos.length, 3);
  });

  test('Identificar anotaciones anuladas', () {
    final estado = EstadoPartido.fromJson(datos);

    expect(estado.estaAnulado(15), isTrue);
    expect(estado.estaAnulado(13), isFalse);
  });

  test('Consultar puntos de cada equipo', () {
    final estado = EstadoPartido.fromJson(datos);

    expect(estado.puntosEquipo('local'), 6);
    expect(estado.puntosEquipo('visitante'), 0);
  });

  test('Identificar tipo de evento', () {
    final estado = EstadoPartido.fromJson(datos);

    expect(estado.eventos.first.esAnotacion, isFalse);
    expect(estado.eventos.last.esAnotacion, isTrue);
    expect(estado.eventos.last.nombre, 'Touchdown');
  });

  test('Rechazar equipos desconocidos', () {
    final estado = EstadoPartido.fromJson(datos);

    expect(() => estado.puntosEquipo('otro'), throwsArgumentError);
  });
}
