import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  static final FirebaseAuth _auth = FirebaseAuth.instance;
  static const String _emailBruna = 'yasduu@gmail.com';

  // Login
  static Future<User?> login(String email, String senha) async {
    try {
      final userCredential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: senha,
      );
      return userCredential.user;
    } catch (e) {
      print('Erro no login: $e');
      return null;
    }
  }

  // Verificar se é a Bruna
  static bool isBruna(User? user) {
    return user?.email == _emailBruna;
  }

  // Logout
  static Future<void> logout() async {
    await _auth.signOut();
  }

  // Usuário atual
  static User? getCurrentUser() {
    return _auth.currentUser;
  }

  // Recuperar senha
  static Future<void> resetPassword(String email) async {
    await _auth.sendPasswordResetEmail(email: email);
  }

  // Alterar senha
  static Future<void> changePassword(String senhaAtual, String novaSenha) async {
    final user = _auth.currentUser;
    if (user == null) throw Exception('Usuário não logado');

    final credential = EmailAuthProvider.credential(
      email: user.email!,
      password: senhaAtual,
    );

    await user.reauthenticateWithCredential(credential);
    await user.updatePassword(novaSenha);
  }
}