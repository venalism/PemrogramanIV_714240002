import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_714240002/login_screen.dart';
import 'package:shared_preferences_714240002/main.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets(
    'Praktikum & Latihan: validates login, binds password controller, displays username on Home, and saves/gets/deletes value in MyShared',
    (WidgetTester tester) async {
      await tester.pumpWidget(const MyApp());
      await tester.pumpAndSettle();

      expect(find.text('Shared Preference'), findsOneWidget);

      final passwordField = tester.widget<TextFormField>(
        find.byType(TextFormField).at(1),
      );
      expect(passwordField.controller, isNotNull);

      await tester.enterText(find.byType(TextFormField).at(0), 'abc');
      await tester.enterText(find.byType(TextFormField).at(1), '12');
      await tester.tap(find.widgetWithText(ElevatedButton, 'Login'));
      await tester.pumpAndSettle();

      expect(find.text('Masukkan minimal 4 karakter'), findsOneWidget);
      expect(find.text('Masukkan minimal 3 karakter'), findsOneWidget);

      await tester.enterText(find.byType(TextFormField).at(0), 'NadiAzzada');
      await tester.enterText(find.byType(TextFormField).at(1), '12345');
      await tester.tap(find.widgetWithText(ElevatedButton, 'Login'));
      await tester.pumpAndSettle();

      expect(find.text('Welcome to Home'), findsOneWidget);
      expect(find.text('NadiAzzada'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.last_page_rounded));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField).at(0), 'ULBI Juara');
      await tester.tap(find.widgetWithText(ElevatedButton, 'Save'));
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(ElevatedButton, 'Get Value'));
      await tester.pumpAndSettle();
      expect(
        tester.widget<TextField>(find.byType(TextField).at(1)).controller?.text,
        'ULBI Juara',
      );

      await tester.tap(find.widgetWithText(ElevatedButton, 'Delete Value'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(ElevatedButton, 'Get Value'));
      await tester.pumpAndSettle();
      expect(
        tester.widget<TextField>(find.byType(TextField).at(1)).controller?.text,
        'null',
      );

      await tester.tap(find.byIcon(Icons.home));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(ElevatedButton, 'Logout'));
      await tester.pumpAndSettle();

      expect(find.text('Shared Preference'), findsOneWidget);
    },
  );

  testWidgets(
    'Remember Me checked persists username across logout and app restart',
    (WidgetTester tester) async {
      await tester.pumpWidget(const MyApp());
      await tester.pumpAndSettle();

      expect(find.text('Remember Me'), findsOneWidget);
      expect(tester.widget<Checkbox>(find.byType(Checkbox)).value, isFalse);

      await tester.enterText(find.byType(TextFormField).at(0), 'Nadi714240002');
      await tester.enterText(find.byType(TextFormField).at(1), '12345');
      await tester.tap(find.byType(Checkbox));
      await tester.pumpAndSettle();
      expect(tester.widget<Checkbox>(find.byType(Checkbox)).value, isTrue);

      await tester.tap(find.widgetWithText(ElevatedButton, 'Login'));
      await tester.pumpAndSettle();
      expect(find.text('Nadi714240002'), findsOneWidget);

      // Logout -> username still saved & populated
      await tester.tap(find.widgetWithText(ElevatedButton, 'Logout'));
      await tester.pumpAndSettle();

      expect(
        tester
            .widget<TextFormField>(find.byType(TextFormField).at(0))
            .controller
            ?.text,
        'Nadi714240002',
      );
      expect(tester.widget<Checkbox>(find.byType(Checkbox)).value, isTrue);

      // Simulate stop & restart app (fresh widget tree reading SharedPreferences)
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
      await tester.pumpWidget(const MyApp());
      await tester.pumpAndSettle();

      expect(
        tester
            .widget<TextFormField>(find.byType(TextFormField).at(0))
            .controller
            ?.text,
        'Nadi714240002',
      );
      expect(tester.widget<Checkbox>(find.byType(Checkbox)).value, isTrue);
    },
  );

  testWidgets(
    'Remember Me unchecked clears previously remembered username and handles unmounted checkLogin safely',
    (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues({
        'login': true,
        'remember_me': true,
        'remembered_username': 'Nadi714240002',
      });

      // Verify unmounting immediately during async checkLogin does not throw
      await tester.pumpWidget(const MaterialApp(home: LoginScreen()));
      await tester.pumpWidget(const MaterialApp(home: SizedBox.shrink()));
      await tester.pumpAndSettle();

      // Mount full app -> prefilled from previous Remember Me
      await tester.pumpWidget(const MyApp());
      await tester.pumpAndSettle();

      expect(
        tester
            .widget<TextFormField>(find.byType(TextFormField).at(0))
            .controller
            ?.text,
        'Nadi714240002',
      );
      expect(tester.widget<Checkbox>(find.byType(Checkbox)).value, isTrue);

      // Uncheck Remember Me, enter password, and Login
      await tester.tap(find.byType(Checkbox));
      await tester.pumpAndSettle();
      expect(tester.widget<Checkbox>(find.byType(Checkbox)).value, isFalse);

      await tester.enterText(find.byType(TextFormField).at(1), '12345');
      await tester.tap(find.widgetWithText(ElevatedButton, 'Login'));
      await tester.pumpAndSettle();

      // Active session still greets user on Home
      expect(find.text('Nadi714240002'), findsOneWidget);

      // Logout -> remembered username was cleared!
      await tester.tap(find.widgetWithText(ElevatedButton, 'Logout'));
      await tester.pumpAndSettle();

      expect(
        tester
            .widget<TextFormField>(find.byType(TextFormField).at(0))
            .controller
            ?.text,
        '',
      );
      expect(tester.widget<Checkbox>(find.byType(Checkbox)).value, isFalse);
    },
  );
}
