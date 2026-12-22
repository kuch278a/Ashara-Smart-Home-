import 'package:smart_life_app/core/errors/failures.dart';
import 'package:smart_life_app/domain/repositories/auth_repository.dart';

class AuthRepoImpl implements AuthRepository {
  final String? userId;

  AuthRepoImpl({this.userId});

  @override
  Future<void> login(String email, String password) async {
    await Future.delayed(const Duration(milliseconds: 400));
    if (email.isEmpty || password.isEmpty) {
      throw AuthFailure(message: 'Email and password are required');
    }
  }

  @override
  Future<void> register(String email, String password) async {
    await Future.delayed(const Duration(milliseconds: 400));
    if (email.isEmpty || password.isEmpty) {
      throw AuthFailure(message: 'Email and password are required');
    }
  }

  @override
  Future<void> logout() async {
    await Future.delayed(const Duration(milliseconds: 200));
  }

  @override
  Future<bool> isLoggedIn() async => userId != null && userId!.isNotEmpty;

  @override
  String? getCurrentUserId() => userId;

  @override
  Stream<bool> get authStateStream =>
      Stream<bool>.periodic(const Duration(seconds: 3), (_) => isLoggedIn());
}
