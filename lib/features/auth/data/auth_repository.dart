// Placeholder repository for auth data operations

class AuthRepository {
  // TODO: Implement authentication calls (Firebase/Auth, local, etc.)
  Future<bool> login(String email, String password) async {
    await Future.delayed(const Duration(milliseconds: 200));
    return email == 'demo@example.com' && password == 'password';
  }
}
