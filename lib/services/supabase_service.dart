import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseService {
  static SupabaseClient get _client => Supabase.instance.client;
  static SupabaseClient get client => Supabase.instance.client;

  static Session? get session => _client.auth.currentSession;

  static Stream<AuthState> authStateChanges() => _client.auth.onAuthStateChange;

  static Future<void> signIn({required String email, required String password}) async {
    await _client.auth.signInWithPassword(email: email, password: password);
  }

  static Future<AuthResponse> signUp({required String email, required String password}) async {
    return _client.auth.signUp(email: email, password: password);
  }

  static Future<void> signOut() async {
    await _client.auth.signOut();
  }
}
