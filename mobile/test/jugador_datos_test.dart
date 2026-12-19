import 'package:flutter_test/flutter_test.dart';
import 'package:flag_broadcast/models/jugador_datos.dart';

void main() {
  test('Preparar datos del jugador', () {
    const datos = JugadorDatos(
      nombre: '  Eduardo Onofre  ',
      numero: 7,
      posicion: 'qb',
    );

    expect(datos.toJson()['nombre'], 'Eduardo Onofre');
    expect(datos.toJson()['numero'], 7);
    expect(datos.toJson()['posicion'], 'QB');
  });

  test('Conservar numero cero', () {
    const datos = JugadorDatos(
      nombre: 'Jugador de prueba',
      numero: 0,
      posicion: 'WR',
    );

    expect(datos.toJson()['numero'], 0);
  });

  test('Enviar solamente campos editables', () {
    const datos = JugadorDatos(
      nombre: 'Jugador de prueba',
      numero: 99,
      posicion: 'wr/db',
    );

    expect(datos.toJson().length, 3);
    expect(datos.toJson()['posicion'], 'WR/DB');
    expect(datos.toJson().containsKey('id'), isFalse);
    expect(datos.toJson().containsKey('equipo_id'), isFalse);
  });
}
