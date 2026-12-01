import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:p11_dio_714240002/data_service.dart';
import 'package:p11_dio_714240002/home_page.dart';
import 'package:p11_dio_714240002/user.dart';
import 'package:p11_dio_714240002/user_card.dart';
import 'package:p11_dio_714240002/user_update_card.dart';

class _FakeAdapter implements HttpClientAdapter {
  final ResponseBody Function(RequestOptions options) handler;
  _FakeAdapter(this.handler);

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    return handler(options);
  }

  @override
  void close({bool force = false}) {}
}

ResponseBody _jsonResponse(Object body, int statusCode) {
  return ResponseBody.fromString(
    jsonEncode(body),
    statusCode,
    headers: {
      Headers.contentTypeHeader: [Headers.jsonContentType],
    },
  );
}

void main() {
  test('UserUpdate.fromJson formats Jakarta timestamp and toString()', () {
    final updated = UserUpdate.fromJson({
      'name': 'Jarjit Ahay',
      'job': 'Pelajar',
      'updatedAt': '2026-12-01T15:30:00.000Z',
    });
    expect(updated.name, 'Jarjit Ahay');
    expect(updated.job, 'Pelajar');
    expect(updated.updatedAt, isNotNull);
    expect(
      updated.toString(),
      contains('User={name=Jarjit Ahay, job=Pelajar, updatedAt='),
    );
    expect(updated.toMap(), {'name': 'Jarjit Ahay', 'job': 'Pelajar'});
  });

  testWidgets(
    'Challenge: Reset clears POST blue card, PUT renders orange UserUpdateCard, Reset clears PUT card, and null responses do not crash',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(375, 667);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      bool simulateServerError = false;
      final dio = Dio(BaseOptions(baseUrl: 'https://reqres.in/api'));
      dio.httpClientAdapter = _FakeAdapter((options) {
        if (simulateServerError) {
          return _jsonResponse({'error': 'server error'}, 500);
        }
        if (options.method == 'GET' && options.path == '/users') {
          return _jsonResponse({
            'data': [
              {
                'id': 1,
                'email': 'george.bluth@reqres.in',
                'first_name': 'George',
                'last_name': 'Bluth',
                'avatar': 'https://reqres.in/img/faces/1-image.jpg',
              },
            ],
          }, 200);
        }
        if (options.method == 'POST' && options.path == '/users') {
          final map = options.data as Map<String, dynamic>;
          return _jsonResponse({
            'id': '804',
            'name': map['name'],
            'job': map['job'],
          }, 201);
        }
        if (options.method == 'PUT' && options.path == '/users/3') {
          final map = options.data as Map<String, dynamic>;
          return _jsonResponse({
            'name': map['name'],
            'job': map['job'],
            'updatedAt': '2026-12-01T15:30:00.000Z',
          }, 200);
        }
        return _jsonResponse({'error': 'not found'}, 404);
      });

      final service = DataService(dioClient: dio);
      await tester.pumpWidget(
        MaterialApp(home: HomePage(dataService: service)),
      );
      await tester.pumpAndSettle();

      // 1. POST renders blue UserCard, then Reset removes it back to "no data"
      await tester.enterText(find.byType(TextField).at(0), 'Leroy Sancho');
      await tester.enterText(find.byType(TextField).at(1), 'Penguasa Bumi');
      await tester.tap(find.widgetWithText(ElevatedButton, 'POST'));
      await tester.pumpAndSettle();

      expect(find.byType(UserCard), findsOneWidget);
      expect(find.text('no data'), findsNothing);

      await tester.tap(find.widgetWithText(ElevatedButton, 'Reset'));
      await tester.pumpAndSettle();

      expect(find.byType(UserCard), findsNothing);
      expect(find.text('no data'), findsOneWidget);
      expect(find.text('-'), findsOneWidget);

      // 2. Show Model list first, then PUT clears list and renders orange UserUpdateCard
      await tester.tap(
        find.widgetWithText(ElevatedButton, 'Model Class User Example'),
      );
      await tester.pumpAndSettle();
      expect(find.text('George Bluth'), findsOneWidget);

      await tester.enterText(find.byType(TextField).at(0), 'Jarjit Ahay');
      await tester.enterText(find.byType(TextField).at(1), 'Pelajar');
      await tester.tap(find.widgetWithText(ElevatedButton, 'PUT'));
      await tester.pumpAndSettle();

      expect(find.text('George Bluth'), findsNothing);
      expect(find.byType(UserUpdateCard), findsOneWidget);
      expect(find.byType(UserCard), findsNothing);
      expect(find.text(': Jarjit Ahay'), findsOneWidget);
      expect(find.text(': Pelajar'), findsOneWidget);
      expect(find.text('Updated At'), findsOneWidget);
      expect(
        find.textContaining('User={name=Jarjit Ahay, job=Pelajar, updatedAt='),
        findsOneWidget,
      );

      final putContainer = tester.widget<Container>(
        find.descendant(
          of: find.byType(UserUpdateCard),
          matching: find.byType(Container),
        ),
      );
      final decoration = putContainer.decoration as BoxDecoration;
      expect(decoration.color, Colors.orange[200]);

      // 3. Reset clears orange UserUpdateCard back to "no data"
      await tester.tap(find.widgetWithText(ElevatedButton, 'Reset'));
      await tester.pumpAndSettle();

      expect(find.byType(UserUpdateCard), findsNothing);
      expect(find.text('no data'), findsOneWidget);

      // 4. Null/500 error on PUT does not crash and shows "no data"
      simulateServerError = true;
      await tester.enterText(find.byType(TextField).at(0), 'Fail User');
      await tester.enterText(find.byType(TextField).at(1), 'Tester');
      await tester.tap(find.widgetWithText(ElevatedButton, 'PUT'));
      await tester.pumpAndSettle();

      expect(find.byType(UserUpdateCard), findsNothing);
      expect(find.text('no data'), findsOneWidget);
    },
  );
}
