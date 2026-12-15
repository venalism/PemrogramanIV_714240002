import 'package:dio_contact/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Form kontak memvalidasi isian dan dapat direset', (
    tester,
  ) async {
    await tester.pumpWidget(const MyApp());
    await tester.enterText(find.byType(TextFormField).first, 'Ani');
    await tester.enterText(find.byType(TextFormField).last, '08xx');
    await tester.tap(find.text('POST'));
    await tester.pump();
    expect(find.text('Masukkan minimal 4 karakter'), findsOneWidget);
    expect(find.text('Nomor HP harus berisi angka'), findsOneWidget);
    await tester.tap(find.text('Reset'));
    await tester.pump();
    expect(find.text('Ani'), findsNothing);
    expect(find.text('Nomor HP harus berisi angka'), findsNothing);
  });
}
