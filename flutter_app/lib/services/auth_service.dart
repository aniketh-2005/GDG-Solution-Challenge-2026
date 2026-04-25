import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../core/network/api_client.dart';
import '../models/user_model.dart';

class AuthService {
  final _auth = FirebaseAuth.instance;
  final _googleSignIn = GoogleSignIn();
  final _api = ApiClient();

  User? get currentFirebaseUser => _auth.currentUser;
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // ── Email / Password ────────────────────────────────────────────────────────

  Future<UserModel> signUp({
    required String email,
    required String password,
    required String name,
    required String role,
  }) async {
    final cred = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    await cred.user?.updateDisplayName(name);

    // Register profile on backend
    try {
      await _api.postPublic('/auth/register', {
        'uid': cred.user!.uid,
        'email': email,
        'name': name,
        'role': role,
      });
    } catch (e) {
      // 409 = already exists, fine
      if (e is ApiException && e.statusCode != 409) rethrow;
    }

    return _fetchProfile();
  }

  Future<UserModel> signIn({
    required String email,
    required String password,
  }) async {
    await _auth.signInWithEmailAndPassword(email: email, password: password);
    return _fetchProfile();
  }

  // ── Google Sign-In ──────────────────────────────────────────────────────────

  Future<UserModel> signInWithGoogle() async {
    final googleUser = await _googleSignIn.signIn();
    if (googleUser == null) throw Exception('Google sign-in cancelled');

    final googleAuth = await googleUser.authentication;
    final credential = GoogleAuthProvider.credential(
      accessToken: googleAuth.accessToken,
      idToken: googleAuth.idToken,
    );

    final cred = await _auth.signInWithCredential(credential);
    final user = cred.user!;

    // Register on backend if new user
    if (cred.additionalUserInfo?.isNewUser == true) {
      try {
        await _api.postPublic('/auth/register', {
          'uid': user.uid,
          'email': user.email ?? '',
          'name': user.displayName ?? user.email?.split('@').first ?? 'User',
          'role': 'student',
        });
      } catch (e) {
        if (e is ApiException && e.statusCode != 409) rethrow;
      }
    }

    return _fetchProfile();
  }

  // ── Sign Out ────────────────────────────────────────────────────────────────

  Future<void> signOut() async {
    await _googleSignIn.signOut();
    await _auth.signOut();
  }

  // ── Profile ─────────────────────────────────────────────────────────────────

  Future<UserModel> _fetchProfile() async {
    try {
      final data = await _api.get('/auth/me');
      return UserModel.fromJson(data);
    } catch (_) {
      final u = _auth.currentUser!;
      return UserModel(
        uid: u.uid,
        email: u.email ?? '',
        name: u.displayName ?? '',
        role: 'student',
      );
    }
  }

  Future<UserModel> getProfile() async => _fetchProfile();
}
