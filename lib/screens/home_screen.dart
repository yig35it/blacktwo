import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'login_screen.dart';
import 'actors_screen.dart';
import 'actor_profile_edit_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _supabase = Supabase.instance.client;
  final TextEditingController _searchController = TextEditingController();
  Map<String, dynamic>? _profile;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showSnackBar(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: const TextStyle(color: Colors.white)),
        backgroundColor: isError ? Colors.red.shade900 : Colors.grey.shade900,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _loadProfile() async {
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) return;

      final data = await _supabase
          .from('profiles')
          .select()
          .eq('id', user.id)
          .maybeSingle();

      if (mounted) {
        setState(() {
          _profile = data;
          _loading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        _showSnackBar("Profil bilgileri yüklenemedi.", isError: true);
        setState(() => _loading = false);
      }
    }
  }

  Future<void> _logout() async {
    try {
      await _supabase.auth.signOut();
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const LoginScreen()),
        );
      }
    } catch (e) {
      _showSnackBar("Çıkış yapılırken bir hata oluştu.", isError: true);
    }
  }

  // ... kodunuzun üst kısımları aynı kalıyor

  @override
  Widget build(BuildContext context) {
    final isModel = _profile?['role'] == 'actor';

    return Scaffold(
      backgroundColor: const Color(0xFF080808),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout_rounded, color: Color(0xFF444444), size: 22),
            onPressed: _logout,
          ),
          const SizedBox(width: 8),
        ],
      ),
      extendBodyBehindAppBar: true,
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: Colors.white, strokeWidth: 1))
          : SafeArea(
              child: SingleChildScrollView( // <-- Hata çözümü için eklendi
                child: Column(
                  children: [
                    const SizedBox(height: 20),

                    // Logo bloğu — login ekranıyla aynı
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Text(
                          'STUDIO',
                          style: GoogleFonts.montserrat(
                            color: const Color.fromARGB(255, 255, 0, 0),
                            fontSize: 12,
                            fontWeight: FontWeight.w400,
                            letterSpacing: 10,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Padding(
                          padding: const EdgeInsets.only(left: 14),
                          child: Text(
                            'BLACK',
                            style: GoogleFonts.cinzel(
                              color: Colors.white,
                              fontSize: 48,
                              fontWeight: FontWeight.w400,
                              letterSpacing: 14,
                              height: 0.9,
                            ),
                          ),
                        ),
                        Transform.translate(
                          offset: const Offset(0, -10),
                          child: Text(
                            'Two',
                            style: GoogleFonts.alexBrush(
                              color: Colors.white,
                              fontSize: 66,
                              fontWeight: FontWeight.w300,
                            ),
                          ),
                        ),
                        Transform.translate(
                          offset: const Offset(0, -12),
                          child: Text(
                            'C A S T   A J A N S İ',
                            style: GoogleFonts.inter(
                              color: const Color.fromARGB(255, 255, 0, 0),
                              fontSize: 10,
                              letterSpacing: 5,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 40),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Hoş geldin,', style: GoogleFonts.inter(color: Colors.grey.shade700, fontSize: 14)),
                            const SizedBox(height: 4),
                            Text(_profile?['full_name'] ?? '', style: GoogleFonts.cinzel(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w800)),
                            const SizedBox(height: 10),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                              decoration: BoxDecoration(
                                color: isModel ? Colors.white.withValues(alpha: 0.08) : const Color(0xFFD4AF37).withValues(alpha: 0.15),
                                border: Border.all(
                                  color: isModel ? Colors.white.withValues(alpha: 0.3) : const Color(0xFFD4AF37).withValues(alpha: 0.5),
                                  width: 1.0,
                                ),
                                borderRadius: BorderRadius.circular(8),
                                boxShadow: [
                                  BoxShadow(
                                    color: (isModel ? Colors.white : const Color(0xFFD4AF37)).withValues(alpha: 0.1),
                                    blurRadius: 10,
                                    spreadRadius: 1,
                                  ),
                                ],
                              ),
                              child: Text(
                                isModel ? 'MODEL' : 'DİREKTÖR',
                                style: GoogleFonts.inter(
                                  color: isModel ? Colors.white : const Color(0xFFD4AF37),
                                  fontSize: 6,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 2.5,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 40),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Text('MENÜ', style: GoogleFonts.cinzel(color: const Color.fromARGB(255, 197, 193, 193), fontSize: 11, letterSpacing: 3)),
                      ),
                    ),
                    const SizedBox(height: 12),
                    // Taşma sorunu yaratan Expanded yerine direkt Column kullanıldı
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: Column(
                        children: isModel
                            ? [
                                _buildCard(icon: Icons.person_outline_rounded, title: 'Profilim', subtitle: 'Bilgilerini güncelle', onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ActorProfileEditScreen()))),
                                _buildCard(icon: Icons.search_rounded, title: 'Projeler', subtitle: 'Açık ilanları gör', onTap: () => _showSnackBar("Projeler yakında.")),
                                _buildCard(icon: Icons.assignment_turned_in_outlined, title: 'Başvurularım', subtitle: 'Durumu takip et', onTap: () => _showSnackBar("Başvurularım yakında.")),
                              ]
                            : [
                                _buildCard(icon: Icons.people_outline_rounded, title: 'Modeller', subtitle: 'Profilleri keşfet', onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ActorsScreen()))),
                                _buildCard(icon: Icons.dashboard_customize_rounded, title: 'Projelerimi Yönet', subtitle: 'İlanları düzenle', onTap: () => _showSnackBar("Yönetim yakında.")),
                                _buildCard(icon: Icons.favorite_border_rounded, title: 'Favorilerim', subtitle: 'Kaydettiğin modeller', onTap: () => _showSnackBar("Favoriler yakında.")),
                              ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
// ... geri kalan metodlarınız aynı kalacak
  Widget _buildCard({required IconData icon, required String title, required String subtitle, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFF0f0f0f),
          border: Border.all(color: const Color(0xFF181818)),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(color: const Color(0xFF1a1a1a), borderRadius: BorderRadius.circular(10)),
              child: Icon(icon, color: const Color(0xFF555555), size: 20),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: GoogleFonts.inter(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 2),
                  Text(subtitle, style: GoogleFonts.inter(color: const Color(0xFF444444), fontSize: 12)),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios_rounded, color: Color(0xFF2a2a2a), size: 14),
          ],
        ),
      ),
    );
  }
}