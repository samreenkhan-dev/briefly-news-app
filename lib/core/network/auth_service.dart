import 'package:supabase_flutter/supabase_flutter.dart';

class AuthService {
  final _supabase = Supabase.instance.client;

  // Sign Up with Email and Password
  Future<AuthResponse> signUp(String email, String password) async {
    return await _supabase.auth.signUp(email: email, password: password);
  }

  // Login with Email and Password
  Future<AuthResponse> signIn(String email, String password) async {
    return await _supabase.auth.signInWithPassword(email: email, password: password);
  }

  // Log Out
  Future<void> signOut() async {
    await _supabase.auth.signOut();
  }

  // Get Current User Email
  String? getUserEmail() => _supabase.auth.currentUser?.email;
}