import 'package:dio_contact/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('Sesi kedaluwarsa dibersihkan dan form login divalidasi', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      'loginStatus': true,
      'username': 'demo',
      'token': 'simulasi',
      'loginTime': DateTime.now()
          .subtract(const Duration(hours: 5))
          .toIso8601String(),
    });
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();
    expect(find.text('Login'), findsOneWidget);
    expect((await SharedPreferences.getInstance()).getKeys(), isEmpty);
    await tester.tap(find.text('Login'));
    await tester.pumpAndSettle();
    expect(find.text('Masukkan minimal 4 karakter'), findsOneWidget);
    expect(find.text('Masukkan minimal 3 karakter'), findsOneWidget);
  });

  testWidgets(
    'Pulihkan sesi, validasi kontak, batalkan lalu konfirmasi logout',
    (tester) async {
      SharedPreferences.setMockInitialValues({
        'loginStatus': true,
        'username': 'demo',
        'token': 'simulasi',
        'loginTime': DateTime.now().toIso8601String(),
      });
      await tester.pumpWidget(const MyApp());
      await tester.pumpAndSettle();
      expect(find.textContaining('demo'), findsOneWidget);
      expect(find.text('simulasi'), findsOneWidget);
      await tester.enterText(find.byType(TextFormField).first, 'Ani');
      await tester.enterText(find.byType(TextFormField).last, '08xx');
      await tester.tap(find.text('POST'));
      await tester.pumpAndSettle();
      expect(find.text('Masukkan minimal 4 karakter'), findsOneWidget);
      expect(find.text('Nomor HP harus berisi angka'), findsOneWidget);
      await tester.tap(find.text('Reset'));
      await tester.pumpAndSettle();
      expect(find.text('Ani'), findsNothing);
      for (final choice in ['Tidak', 'Ya']) {
        await tester.tap(find.byIcon(Icons.logout));
        await tester.pumpAndSettle();
        await tester.tap(find.text(choice));
        await tester.pumpAndSettle();
      }
      expect(find.text('Login'), findsOneWidget);
      expect((await SharedPreferences.getInstance()).getKeys(), isEmpty);
    },
  );
}
