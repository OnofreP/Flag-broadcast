import 'package:flutter_test/flutter_test.dart';
import 'package:flag_broadcast/models/equipo_datos.dart';

void main() {
  test('Preparar datos para registrar un equipo', () {
    const datos = EquipoDatos(
      nombre: '  Halcones  ',
      abreviatura: 'hal',
      colorPrimario: '#15803d',
      colorSecundario: '#ffffff',
    );

    final json = datos.toJson();

    expect(json['nombre'], 'Halcones');
    expect(json['abreviatura'], 'HAL');
    expect(json['color_primario'], '#15803D');
    expect(json['color_secundario'], '#FFFFFF');
  });

  test('Enviar solamente los campos editables', () {
    const datos = EquipoDatos(
      nombre: 'Titanes',
      abreviatura: 'TIT',
      colorPrimario: '#AC3041',
      colorSecundario: '#FFFFFF',
    );

    expect(datos.toJson().length, 4);
    expect(datos.toJson().containsKey('id'), isFalse);
    expect(datos.toJson().containsKey('activo'), isFalse);
  });
}
