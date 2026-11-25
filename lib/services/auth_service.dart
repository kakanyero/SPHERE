import 'package:supabase_flutter/supabase_flutter.dart';

/// Wraps Supabase auth. Put at lib/services/auth_service.dart
class AuthService {
  final SupabaseClient _supabase = Supabase.instance.client;

  User? get currentUser => _supabase.auth.currentUser;
  bool get isSignedIn => currentUser != null;

  Future<AuthResponse> signInWithEmail(String email, String password) {
    return _supabase.auth.signInWithPassword(email: email, password: password);
  }

  /// fullName/phone go into user metadata; the `handle_new_user` trigger
  /// copies them into the `profiles` table.
  Future<AuthResponse> signUpWithEmail(
    String email,
    String password, {
    String? fullName,
    String? phone,
  }) {
    return _supabase.auth.signUp(
      email: email,
      password: password,
      data: {'full_name': fullName, 'phone': phone},
    );
  }

  Future<void> signOut() => _supabase.auth.signOut();

  /// Used by the Change Password screen when signed in.
  Future<UserResponse> updatePassword(String newPassword) {
    return _supabase.auth.updateUser(UserAttributes(password: newPassword));
  }
}