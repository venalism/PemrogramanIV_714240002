import 'package:dio/dio.dart';

import '../model/contact_model.dart';
import '../model/login_model.dart';

class ApiServices {
  final Dio dio = Dio(
    BaseOptions(
      baseUrl: const String.fromEnvironment(
        'CONTACT_API_URL',
        defaultValue: 'https://contactsapi-production.up.railway.app',
      ),
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 15),
      contentType: Headers.jsonContentType,
    ),
  );

  Future<LoginResponse?> login(LoginInput input) async {
    try {
      final response = await dio.post(
        '/login',
        data: input.toJson(),
        options: Options(
          validateStatus: (status) => status != null && status >= 200,
        ),
      );
      final body = response.data;
      if (body is! Map<String, dynamic>) return null;
      final status = response.statusCode;
      if (status != 200) {
        return LoginResponse(
          status: status ?? 500,
          message: body['message'] is String ? body['message'] : 'Login gagal.',
        );
      }
      if (body['status'] is! int ||
          body['message'] is! String ||
          (body['token'] != null && body['token'] is! String)) {
        return null;
      }
      return LoginResponse.fromJson(body);
    } on DioException {
      return null;
    }
  }

  Future<List<ContactsModel>> getAllContact() async {
    final response = await dio.get('/contacts');
    return (response.data['data'] as List)
        .map((json) => ContactsModel.fromJson(json))
        .toList();
  }

  Future<ContactsModel> getSingleContact(String id) async {
    final response = await dio.get('/contacts/${Uri.encodeComponent(id)}');
    return ContactsModel.fromJson(response.data);
  }

  Future<ContactResponse> postContact(ContactInput input) async {
    final response = await dio.post('/insert', data: input.toJson());
    return ContactResponse.fromJson(response.data);
  }

  Future<ContactResponse> putContact(String id, ContactInput input) async {
    final response = await dio.put(
      '/update/${Uri.encodeComponent(id)}',
      data: input.toJson(),
    );
    return ContactResponse.fromJson(response.data);
  }

  Future<ContactResponse> deleteContact(String id) async {
    final response = await dio.delete('/delete/${Uri.encodeComponent(id)}');
    return ContactResponse.fromJson(response.data);
  }
}
