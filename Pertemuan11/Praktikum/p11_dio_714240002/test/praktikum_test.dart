import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:p11_dio_714240002/data_service.dart';
import 'package:p11_dio_714240002/home_page.dart';
import 'package:p11_dio_714240002/user.dart';
import 'package:p11_dio_714240002/user_card.dart';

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
  test('User.fromJson and UserCreate.fromJson handle string and int ids', () {
    final user = User.fromJson({
      'id': 1,
      'email': 'george.bluth@reqres.in',
      'first_name': 'George',
      'last_name': 'Bluth',
      'avatar': 'https://reqres.in/img/faces/1-image.jpg',
    });
    expect(user.id, 1);
    expect(user.firstName, 'George');
    expect(user.lastName, 'Bluth');

    final createdStr = UserCreate.fromJson({
      'id': '401',
      'name': 'Nadi Azzada',
      'job': 'Engineer',
    });
    expect(createdStr.id, '401');
    expect(createdStr.createdAt, isNotNull);
    expect(
      createdStr.toString(),
      contains('User={id=401, name=Nadi Azzada, job=Engineer, createdAt='),
    );

    final createdInt = UserCreate.fromJson({
      'id': 99,
      'name': 'Akbar',
      'job': 'Architect',
    });
    expect(createdInt.id, '99');
  });

  testWidgets(
    'Praktikum HomePage fits 375x667 and handles GET, POST validation, POST card, DELETE, Model list, and switching back to GET',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(375, 667);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final dio = Dio(BaseOptions(baseUrl: 'https://reqres.in/api'));
      dio.httpClientAdapter = _FakeAdapter((options) {
        if (options.method == 'GET' && options.path == '/users') {
          return _jsonResponse({
            'page': 1,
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
            'id': '777',
            'name': map['name'],
            'job': map['job'],
            'createdAt': '2026-12-01T15:00:00.000Z',
          }, 201);
        }
        if (options.method == 'DELETE' && options.path == '/users/4') {
          return ResponseBody.fromString('', 204);
        }
        return _jsonResponse({'error': 'not found'}, 404);
      });

      final service = DataService(dioClient: dio);

      await tester.pumpWidget(
        MaterialApp(home: HomePage(dataService: service)),
      );
      await tester.pumpAndSettle();

      expect(find.text('REST API (DIO)'), findsOneWidget);
      expect(find.text('no data'), findsOneWidget);

      // Empty POST shows validation snackbar
      await tester.tap(find.widgetWithText(ElevatedButton, 'POST'));
      await tester.pump();
      expect(find.text('Semua field harus diisi'), findsOneWidget);
      ScaffoldMessenger.of(
        tester.element(find.byType(Scaffold)),
      ).clearSnackBars();
      await tester.pumpAndSettle();

      // Valid POST renders blue UserCard and clears text fields
      await tester.enterText(find.byType(TextField).at(0), 'Nadi Azzada');
      await tester.enterText(find.byType(TextField).at(1), 'Mobile Dev');
      await tester.tap(find.widgetWithText(ElevatedButton, 'POST'));
      await tester.pumpAndSettle();

      expect(find.byType(UserCard), findsOneWidget);
      expect(find.text(': 777'), findsOneWidget);
      expect(find.text(': Nadi Azzada'), findsOneWidget);
      expect(find.text(': Mobile Dev'), findsOneWidget);
      expect(
        tester.widget<TextField>(find.byType(TextField).at(0)).controller?.text,
        isEmpty,
      );

      // Model Class User Example populates ListView
      await tester.tap(
        find.widgetWithText(ElevatedButton, 'Model Class User Example'),
      );
      await tester.pumpAndSettle();
      expect(find.text('George Bluth'), findsOneWidget);
      expect(find.text('george.bluth@reqres.in'), findsOneWidget);

      // Review Focus #4: tapping GET after Model Class User Example clears _users so _result is visible
      await tester.tap(find.widgetWithText(ElevatedButton, 'GET'));
      await tester.pumpAndSettle();
      expect(find.text('George Bluth'), findsNothing);
      expect(find.textContaining('george.bluth@reqres.in'), findsOneWidget);

      // DELETE updates result text to "Delete user success"
      await tester.tap(find.widgetWithText(ElevatedButton, 'DELETE'));
      await tester.pumpAndSettle();
      expect(find.text('Delete user success'), findsOneWidget);
    },
  );
}
