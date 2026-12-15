class LoginInput {
  const LoginInput({required this.username, required this.password});
  final String username;
  final String password;

  Map<String, String> toJson() => {'username': username, 'password': password};
}

class LoginResponse {
  const LoginResponse({
    required this.status,
    required this.message,
    this.token,
  });
  final int status;
  final String message;
  final String? token;

  factory LoginResponse.fromJson(Map<String, dynamic> json) => LoginResponse(
    status: json['status'],
    message: json['message'],
    token: json['token'],
  );
}
