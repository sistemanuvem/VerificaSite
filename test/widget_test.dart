import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:verifica_site/screens/home_screen.dart';

void main() {
  testWidgets('HomeScreen shows empty state with no links',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});

    await tester.pumpWidget(const MaterialApp(home: HomeScreen()));
    await tester.pump();

    expect(find.text('VerificaSite'), findsOneWidget);
    expect(find.textContaining('Nenhum link cadastrado'), findsOneWidget);
  });
}
