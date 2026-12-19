import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flag_broadcast/main.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('Flag Broadcast inicia correctamente', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});

    await tester.pumpWidget(const FlagBroadcastApp());

    await tester.pump();

    expect(find.text('FLAG BROADCAST'), findsOneWidget);

    expect(find.text('Version 0.1.0'), findsOneWidget);

    expect(find.text('REALIZACIÓN'), findsOneWidget);

    // Desmontar la pantalla para cancelar el timer.
    await tester.pumpWidget(const SizedBox.shrink());

    await tester.pump(const Duration(seconds: 6));
  });
}
