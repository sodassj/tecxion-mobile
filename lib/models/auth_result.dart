import 'user_model.dart';

class AuthResult {
  final bool success;
  final String? message;
  final UserModel? user;
  final String? error;

  AuthResult({required this.success, this.message, this.user, this.error});

  factory AuthResult.success(UserModel? user, [String? message]) {
    return AuthResult(success: true, user: user, message: message);
  }

  factory AuthResult.failure(String error) {
    return AuthResult(success: false, error: error);
  }
}
