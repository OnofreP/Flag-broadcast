import 'package:flutter_test/flutter_test.dart';

import 'package:flag_broadcast/models/estado_obs.dart';

void main() {
  test('Interpretar el estado de OBS', () {
    final estado = EstadoObs.fromJson({
      'obs_conectado': true,
      'escena_activa': 'CAM 1 - WEBCAM',
      'camaras': [
        {
          'numero': 1,
          'escena': 'CAM 1 - WEBCAM',
          'disponible': true,
          'al_aire': true,
        },
        {
          'numero': 2,
          'escena': 'CAM 2 - PRUEBA',
          'disponible': true,
          'al_aire': false,
        },
      ],
    });

    expect(estado.conectado, isTrue);
    expect(estado.camaras.length, 2);
    expect(estado.camaras.first.alAire, isTrue);
    expect(estado.camaras.last.alAire, isFalse);
  });
}
