import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/auth_service.dart';
import '../models/user_model.dart';

final authServiceProvider = Provider<AuthService>((ref) => AuthService());

/// Reactive backend profile — auto-fetches whenever Firebase user changes.
/// This is the single source of truth for the logged-in user across all screens.
final currentUserProvider = StreamProvider<UserModel?>((ref) async* {
  final authService = ref.read(authServiceProvider);

  await for (final firebaseUser in FirebaseAuth.instance.authStateChanges()) {
    if (firebaseUser == null) {
      yield null;
    } else {
      try {
        final profile = await authService.getProfile();
        yield profile;
      } catch (_) {
        // Fallback: build a UserModel directly from Firebase user
        yield UserModel(
          uid: firebaseUser.uid,
          email: firebaseUser.email ?? '',
          name: firebaseUser.displayName ?? firebaseUser.email?.split('@').first ?? 'User',
          role: 'student',
          impactScore: 0.0,
        );
      }
    }
  }
});
