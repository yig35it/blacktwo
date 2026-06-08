import 'package:flutter/material.dart';

class ActorDetailScreen extends StatelessWidget {
  final Map<String, dynamic> actor;

  const ActorDetailScreen({super.key, required this.actor});

  @override
  Widget build(BuildContext context) {
    final name = actor['profiles']?['full_name'] ?? 'İsimsiz';
    final city = actor['profiles']?['city'] ?? '';
    final phone = actor['profiles']?['phone'] ?? '';
    final age = actor['age'];
    final heightCm = actor['height_cm'];
    final weightKg = actor['weight_kg'];
    final eyeColor = actor['eye_color'] ?? '';
    final hairColor = actor['hair_color'] ?? '';
    final gender = actor['gender'] ?? '';
    final bio = actor['bio'] ?? '';
    final isAvailable = actor['is_available'] ?? true;
    final skills = List<String>.from(actor['skills'] ?? []);
    final languages = List<String>.from(actor['languages'] ?? []);
    final initials = name
        .split(' ')
        .map((e) => e.isNotEmpty ? e[0] : '')
        .take(2)
        .join();

    return Scaffold(
      backgroundColor: const Color(0xFF080808),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Üst bar
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: const Icon(
                        Icons.arrow_back_ios_rounded,
                        color: Colors.white,
                        size: 18,
                      ),
                    ),
                    const Spacer(),
                    const Icon(
                      Icons.favorite_border_rounded,
                      color: Color(0xFF444444),
                      size: 22,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 32),

              // Avatar
              Center(
                child: Container(
                  width: 90,
                  height: 90,
                  decoration: BoxDecoration(
                    color: const Color(0xFF1a1a1a),
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: const Color(0xFF222222)),
                  ),
                  child: Center(
                    child: Text(
                      initials.toUpperCase(),
                      style: const TextStyle(
                        color: Color(0xFF555555),
                        fontSize: 28,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // İsim, şehir, müsaitlik, telefon
              Center(
                child: Column(
                  children: [
                    Text(
                      name,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.5,
                      ),
                    ),
                    if (city.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        city,
                        style: const TextStyle(
                          color: Color(0xFF444444),
                          fontSize: 13,
                        ),
                      ),
                    ],
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 5),
                      decoration: BoxDecoration(
                        color: isAvailable
                            ? const Color(0xFF0a1a0a)
                            : const Color(0xFF1a0a0a),
                        border: Border.all(
                          color: isAvailable
                              ? const Color(0xFF1a3a1a)
                              : const Color(0xFF3a1a1a),
                        ),
                        borderRadius: BorderRadius.circular(99),
                      ),
                      child: Text(
                        isAvailable ? 'MÜSAİT' : 'MÜSAİT DEĞİL',
                        style: TextStyle(
                          color: isAvailable
                              ? const Color(0xFF4a9a4a)
                              : const Color(0xFF9a4a4a),
                          fontSize: 10,
                          letterSpacing: 2,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    if (phone.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 10),
                        decoration: BoxDecoration(
                          color: const Color(0xFF111111),
                          border:
                              Border.all(color: const Color(0xFF1e1e1e)),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.phone_outlined,
                                color: Color(0xFF555555), size: 16),
                            const SizedBox(width: 8),
                            Text(
                              phone,
                              style: const TextStyle(
                                  color: Color(0xFF888888), fontSize: 14),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),

              const SizedBox(height: 36),

              // Fiziksel bilgiler
              _buildSection(
                context,
                title: 'FİZİKSEL ÖZELLİKLER',
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    if (age != null) _buildInfoChip('$age yaş'),
                    if (gender.isNotEmpty) _buildInfoChip(gender),
                    if (heightCm != null) _buildInfoChip('$heightCm cm'),
                    if (weightKg != null) _buildInfoChip('$weightKg kg'),
                    if (eyeColor.isNotEmpty) _buildInfoChip('$eyeColor göz'),
                    if (hairColor.isNotEmpty)
                      _buildInfoChip('$hairColor saç'),
                  ],
                ),
              ),

              // Yetenekler
              if (skills.isNotEmpty)
                _buildSection(
                  context,
                  title: 'YETENEKLER',
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children:
                        skills.map((s) => _buildInfoChip(s)).toList(),
                  ),
                ),

              // Diller
              if (languages.isNotEmpty)
                _buildSection(
                  context,
                  title: 'DİLLER',
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children:
                        languages.map((l) => _buildInfoChip(l)).toList(),
                  ),
                ),

              // Biyografi
              if (bio.isNotEmpty)
                _buildSection(
                  context,
                  title: 'BİYOGRAFİ',
                  child: Text(
                    bio,
                    style: const TextStyle(
                      color: Color(0xFF666666),
                      fontSize: 14,
                      height: 1.6,
                    ),
                  ),
                ),

              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSection(BuildContext context,
      {required String title, required Widget child}) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: Color(0xFF333333),
              fontSize: 10,
              letterSpacing: 3,
            ),
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }

  Widget _buildInfoChip(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFF111111),
        border: Border.all(color: const Color(0xFF1e1e1e)),
        borderRadius: BorderRadius.circular(99),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: Color(0xFF666666),
          fontSize: 12,
        ),
      ),
    );
  }
}