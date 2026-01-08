import '../data/auth_repository.dart';

class AuthService {
  final AuthRepository _repo;

  AuthService(this._repo);

  Future<bool> signIn(String email, String password) {
    return _repo.login(email, password);
  }
}
