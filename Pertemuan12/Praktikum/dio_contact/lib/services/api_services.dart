import 'package:dio/dio.dart';

import '../model/contact_model.dart';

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
