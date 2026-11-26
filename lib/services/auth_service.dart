import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

class AuthService {
  final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn();

  // Verifica o usuário autenticado
  User? get currentUser => _firebaseAuth.currentUser;

  // verifica as auteraçoes na autenticação
  Stream<User?> get authStateChanges => _firebaseAuth.authStateChanges();

  // Cadastro com e-mail e senha
  Future<UserCredential> cadastrar({
    required String nome,
    required String email,
    required String senha,
  }) async {
    final credencial = await _firebaseAuth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: senha,
    );

    final usuario = credencial.user;

    if (usuario != null) {
      await usuario.updateDisplayName(nome.trim());
      await usuario.reload();
    }

    return credencial;
  }

  // Login com e-mail e senha
  Future<UserCredential> login({
    required String email,
    required String senha,
  }) async {
    return await _firebaseAuth.signInWithEmailAndPassword(
      email: email.trim(),
      password: senha,
    );
  }

  // Login com Google
  Future<UserCredential?> loginComGoogle() async {
    final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();

    // Usuario cancelou a seleção da conta
    if (googleUser == null) {
      return null;
    }

    final GoogleSignInAuthentication googleAuth =
        await googleUser.authentication;

    final credential = GoogleAuthProvider.credential(
      accessToken: googleAuth.accessToken,
      idToken: googleAuth.idToken,
    );

    return await _firebaseAuth.signInWithCredential(credential);
  }

  // Logout
  Future<void> logout() async {
    await _googleSignIn.signOut();
    await _firebaseAuth.signOut();
  }
}
