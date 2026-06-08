import 'package:supabase_flutter/supabase_flutter.dart';

class AuthService {
  final _supabase = Supabase.instance.client;

  Future<void> signUp({
    required String email,
    required String password,
    required String fullName,
    required String role,
    String? city,
    String? phone,
  }) async {
    // 🛠️ RADİKAL VE KESİN ÇÖZÜM: Sürüm hatası veren tüm ekstra parametreleri kaldırdık.
    // Supabase, yönlendirmeyi panelde (Site URL) yaptığın ayarlardan otomatik okuyacak.
    final response = await _supabase.auth.signUp(
      email: email,
      password: password,
    );

    if (response.user != null) {
      await _supabase.from('profiles').insert({
        'id': response.user!.id,
        'role': role,
        'full_name': fullName,
        'city': city,
        'phone': phone,
      });

      if (role == 'actor') {
        await _supabase.from('actors').insert({
          'id': response.user!.id,
        });
      }
    }
  }

  Future<void> signIn({
    required String email,
    required String password,
  }) async {
    await _supabase.auth.signInWithPassword(
      email: email,
      password: password,
    );
  }

  Future<void> signOut() async {
    await _supabase.auth.signOut();
  }

  User? get currentUser => _supabase.auth.currentUser;
}