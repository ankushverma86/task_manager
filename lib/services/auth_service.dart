class AuthService {
  // Simulated user data (replace with Firebase later)
  final Map<String, String> _users = {};

  // Simulate Sign Up
  Future<String?> signUp(String email, String password) async {
    await Future.delayed(const Duration(seconds: 1));

    if (_users.containsKey(email)) {
      return 'Email already in use.';
    }

    _users[email] = password;
    return null; // success
  }

  // Simulate Login
  Future<String?> login(String email, String password) async {
    await Future.delayed(const Duration(seconds: 1));

    if (!_users.containsKey(email)) {
      return 'User not found.';
    }

    if (_users[email] != password) {
      return 'Incorrect password.';
    }

    return null; // success
  }

  // Optional logout function
  Future<void> logout() async {
    await Future.delayed(const Duration(milliseconds: 500));
  }
}
