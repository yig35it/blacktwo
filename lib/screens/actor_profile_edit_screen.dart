import 'package:flutter/material.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ActorProfileEditScreen extends StatefulWidget {
  const ActorProfileEditScreen({super.key});

  @override
  State<ActorProfileEditScreen> createState() => _ActorProfileEditScreenState();
}

class _ActorProfileEditScreenState extends State<ActorProfileEditScreen> {
  final _supabase = Supabase.instance.client;
  bool _loading = true;
  bool _saving = false;
  bool _uploadingPhoto = false;

  final _bioController = TextEditingController();

  // Dropdown ile seçilen değerler
  int? _selectedAge;
  int? _selectedHeight;
  int? _selectedWeight;
  String? _selectedEyeColor;
  String? _selectedHairColor;
  String _gender = '';
  bool _isAvailable = true;
  List<String> _skills = [];
  List<String> _languages = [];
  String? _photoUrl;

  final List<String> _genderOptions = ['Erkek', 'Kadın', 'Diğer'];

  final List<String> _eyeColorOptions = [
    'Siyah', 'Kahverengi', 'Ela', 'Yeşil', 'Mavi', 'Gri', 'Ela-Yeşil',
  ];

  final List<String> _hairColorOptions = [
    'Siyah', 'Kahverengi', 'Koyu Kahve', 'Açık Kahve',
    'Sarı', 'Kızıl', 'Gri', 'Beyaz', 'Boyalı',
  ];

  final List<String> _skillOptions = [
    'Dans', 'Bale', 'Hip-Hop', 'Zumba', 'Yüzme', 'Dalış',
    'Gitar', 'Piyano', 'Keman', 'Davul', 'Şarkı Söyleme', 'Vokal',
    'Akrobasi', 'Jimnastik', 'Dövüş Sanatları', 'Boks', 'Judo', 'Karate',
    'At Binme', 'Ehliyet (B)', 'Ehliyet (A)', 'Motosiklet',
    'Futbol', 'Basketbol', 'Tenis', 'Silah Kullanımı',
    'Dublör', 'Seslendirme', 'Komedi', 'İmprovizasyon', 'Şiir / Hitabet',
  ];

  final List<String> _languageOptions = [
    'Türkçe', 'İngilizce', 'Almanca', 'Fransızca', 'İspanyolca',
    'İtalyanca', 'Rusça', 'Arapça', 'Japonca', 'Çince',
    'Korece', 'Portekizce', 'Hollandaca', 'Yunanca', 'Kürtçe',
  ];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    _bioController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) return;

      final data = await _supabase
          .from('actors')
          .select()
          .eq('id', user.id)
          .single();

      setState(() {
        _selectedAge = data['age'];
        _selectedHeight = data['height_cm'];
        _selectedWeight = data['weight_kg'];
        _selectedEyeColor = data['eye_color'];
        _selectedHairColor = data['hair_color'];
        _bioController.text = data['bio'] ?? '';

        final rawGender = (data['gender'] ?? '').toString();
        if (rawGender == 'erkek') {
          _gender = 'Erkek';
        } else if (rawGender == 'kadın') {
          _gender = 'Kadın';
        } else if (rawGender == 'diğer') {
          _gender = 'Diğer';
        } else {
          _gender = rawGender;
        }

        _isAvailable = data['is_available'] ?? true;
        _skills = List<String>.from(data['skills'] ?? []);
        _languages = List<String>.from(data['languages'] ?? []);
        _photoUrl = data['photo_url'];
        _loading = false;
      });
    } catch (e) {
      setState(() => _loading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Veri yüklenemedi: $e'),
            backgroundColor: const Color(0xFF1A1A1A),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  Future<void> _pickAndUploadPhoto() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery);
    if (picked == null) return;

    setState(() => _uploadingPhoto = true);

    try {
      final user = _supabase.auth.currentUser!;
      final imageBytes = await picked.readAsBytes();

      // Fotoğrafı sıkıştır — kaliteyi koruyarak dosya boyutunu küçült
      final compressed = await FlutterImageCompress.compressWithList(
        imageBytes,
        minWidth: 1080,
        minHeight: 1440,
        quality: 80,
        format: CompressFormat.jpeg,
      );

      // Supabase Storage'a yükle, varsa üzerine yaz
      final filePath = '${user.id}.jpg';
      await _supabase.storage.from('avatars').uploadBinary(
        filePath,
        compressed,
        fileOptions: const FileOptions(contentType: 'image/jpeg', upsert: true),
      );

      // Public URL al + cache bypass için timestamp ekle
      final url = _supabase.storage.from('avatars').getPublicUrl(filePath);
      final urlWithTimestamp = '$url?t=${DateTime.now().millisecondsSinceEpoch}';

      await _supabase.from('actors').update({
        'photo_url': urlWithTimestamp,
      }).eq('id', user.id);

      setState(() => _photoUrl = urlWithTimestamp);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Fotoğraf güncellendi', style: TextStyle(color: Colors.black)),
            backgroundColor: Colors.white,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Fotoğraf yüklenemedi: $e'),
            backgroundColor: const Color(0xFF1A1A1A),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }

    setState(() => _uploadingPhoto = false);
  }

  Future<void> _save() async {
    if (_saving) return;
    setState(() => _saving = true);

    try {
      final user = _supabase.auth.currentUser;
      if (user == null) {
        throw Exception('Oturum bulunamadı.');
      }

      await _supabase.from('actors').update({
        'age': _selectedAge,
        'height_cm': _selectedHeight,
        'weight_kg': _selectedWeight,
        'eye_color': _selectedEyeColor,
        'hair_color': _selectedHairColor,
        'bio': _bioController.text.trim(),
        'gender': _gender.toLowerCase().isEmpty ? null : _gender.toLowerCase(),
        'is_available': _isAvailable,
        'skills': _skills,
        'languages': _languages,
      }).eq('id', user.id);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Profil kaydedildi',
                style: TextStyle(color: Colors.black, fontWeight: FontWeight.w600)),
            backgroundColor: Colors.white,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Hata: $e'),
            backgroundColor: const Color(0xFF1A1A1A),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  // Sayı seçim paneli — yaş, boy, kilo için
  void _showNumberPicker(
    String title,
    int min,
    int max,
    String unit,
    int? current,
    Function(int) onSelect,
  ) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF0f0f0f),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              margin: const EdgeInsets.only(top: 12, bottom: 8),
              width: 36,
              height: 3,
              decoration: BoxDecoration(
                color: const Color(0xFF333333),
                borderRadius: BorderRadius.circular(99),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 3,
                    )),
              ),
            ),
            const Divider(color: Color(0xFF1a1a1a), height: 1),
            SizedBox(
              height: 200,
              child: ListView.builder(
                itemCount: max - min + 1,
                itemBuilder: (context, index) {
                  final value = min + index;
                  final isSelected = value == current;
                  return GestureDetector(
                    onTap: () {
                      onSelect(value);
                      Navigator.pop(context);
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 24, vertical: 14),
                      color: isSelected
                          ? const Color(0xFF1a1a1a)
                          : Colors.transparent,
                      child: Row(
                        children: [
                          Text(
                            '$value $unit',
                            style: TextStyle(
                              color: isSelected
                                  ? Colors.white
                                  : const Color(0xFF666666),
                              fontSize: 15,
                              fontWeight: isSelected
                                  ? FontWeight.w600
                                  : FontWeight.normal,
                            ),
                          ),
                          const Spacer(),
                          if (isSelected)
                            const Icon(Icons.check_rounded,
                                color: Colors.white, size: 16),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 16),
          ],
        );
      },
    );
  }

  // Tekli seçim paneli — göz ve saç rengi için
  void _showSingleSelectSheet(
    String title,
    List<String> options,
    String? current,
    Function(String) onSelect,
  ) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF0f0f0f),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              margin: const EdgeInsets.only(top: 12, bottom: 8),
              width: 36,
              height: 3,
              decoration: BoxDecoration(
                color: const Color(0xFF333333),
                borderRadius: BorderRadius.circular(99),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 3,
                    )),
              ),
            ),
            const Divider(color: Color(0xFF1a1a1a), height: 1),
            ...options.map((opt) {
              final isSelected = opt == current;
              return GestureDetector(
                onTap: () {
                  onSelect(opt);
                  Navigator.pop(context);
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 24, vertical: 14),
                  color: isSelected
                      ? const Color(0xFF1a1a1a)
                      : Colors.transparent,
                  child: Row(
                    children: [
                      Text(opt,
                          style: TextStyle(
                            color: isSelected
                                ? Colors.white
                                : const Color(0xFF666666),
                            fontSize: 15,
                            fontWeight: isSelected
                                ? FontWeight.w600
                                : FontWeight.normal,
                          )),
                      const Spacer(),
                      if (isSelected)
                        const Icon(Icons.check_rounded,
                            color: Colors.white, size: 16),
                    ],
                  ),
                ),
              );
            }),
            const SizedBox(height: 16),
          ],
        );
      },
    );
  }

  // Çoklu seçim paneli — yetenek ve dil seçimi için
  void _showMultiSelectSheet(
    String title,
    List<String> options,
    List<String> selected,
    Function(List<String>) onConfirm,
  ) {
    final temp = List<String>.from(selected);

    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF0f0f0f),
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModal) {
            return DraggableScrollableSheet(
              initialChildSize: 0.7,
              maxChildSize: 0.95,
              minChildSize: 0.4,
              expand: false,
              builder: (context, scroll) {
                return Column(
                  children: [
                    Container(
                      margin: const EdgeInsets.only(top: 12, bottom: 8),
                      width: 36,
                      height: 3,
                      decoration: BoxDecoration(
                        color: const Color(0xFF333333),
                        borderRadius: BorderRadius.circular(99),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(24, 8, 24, 0),
                      child: Row(
                        children: [
                          Text(title,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 3,
                              )),
                          const Spacer(),
                          GestureDetector(
                            onTap: () => setModal(() => temp.clear()),
                            child: const Text('Temizle',
                                style: TextStyle(
                                    color: Color(0xFF555555), fontSize: 12)),
                          ),
                        ],
                      ),
                    ),
                    const Divider(color: Color(0xFF1a1a1a), height: 24),
                    Expanded(
                      child: ListView(
                        controller: scroll,
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        children: [
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: options.map((opt) {
                              final isSelected = temp.contains(opt);
                              return GestureDetector(
                                onTap: () {
                                  setModal(() {
                                    if (isSelected) {
                                      temp.remove(opt);
                                    } else {
                                      temp.add(opt);
                                    }
                                  });
                                },
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 150),
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 14, vertical: 8),
                                  decoration: BoxDecoration(
                                    color: isSelected
                                        ? Colors.white
                                        : Colors.transparent,
                                    border: Border.all(
                                      color: isSelected
                                          ? Colors.white
                                          : const Color(0xFF222222),
                                    ),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Text(opt,
                                      style: TextStyle(
                                        color: isSelected
                                            ? Colors.black
                                            : const Color(0xFF666666),
                                        fontSize: 13,
                                        fontWeight: FontWeight.w500,
                                      )),
                                ),
                              );
                            }).toList(),
                          ),
                          const SizedBox(height: 40),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
                      child: SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          onPressed: () {
                            onConfirm(temp);
                            Navigator.pop(context);
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: Colors.black,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(6)),
                            elevation: 0,
                          ),
                          child: Text(
                            'UYGULA${temp.isNotEmpty ? ' (${temp.length})' : ''}',
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 2,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: _loading
          ? const Center(
              child: CircularProgressIndicator(
                  color: Colors.white, strokeWidth: 1))
          : Stack(
              children: [
                SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Portfolyo fotoğrafı
                      GestureDetector(
                        onTap: _uploadingPhoto ? null : _pickAndUploadPhoto,
                        child: Stack(
                          children: [
                            Container(
                              height:
                                  MediaQuery.of(context).size.height * 0.48,
                              width: double.infinity,
                              decoration: const BoxDecoration(
                                  color: Color(0xFF0D0D0D)),
                              child: _uploadingPhoto
                                  ? const Center(
                                      child: CircularProgressIndicator(
                                          color: Colors.white, strokeWidth: 1.5))
                                  : _photoUrl != null
                                      ? ShaderMask(
                                          shaderCallback: (rect) =>
                                              const LinearGradient(
                                            begin: Alignment.topCenter,
                                            end: Alignment.bottomCenter,
                                            colors: [
                                              Colors.black,
                                              Colors.transparent
                                            ],
                                            stops: [0.75, 1.0],
                                          ).createShader(Rect.fromLTRB(
                                              0, 0, rect.width, rect.height)),
                                          blendMode: BlendMode.dstIn,
                                          child: Image.network(_photoUrl!,
                                              fit: BoxFit.cover),
                                        )
                                      : const Center(
                                          child: Column(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: [
                                              Icon(Icons.add_a_photo_outlined,
                                                  color: Color(0xFF444444),
                                                  size: 32),
                                              SizedBox(height: 12),
                                              Text('PORTFOLYO FOTOĞRAFI EKLE',
                                                  style: TextStyle(
                                                      color: Color(0xFF444444),
                                                      fontSize: 10,
                                                      letterSpacing: 2)),
                                            ],
                                          ),
                                        ),
                            ),
                            if (_photoUrl != null && !_uploadingPhoto)
                              Positioned(
                                bottom: 24,
                                right: 24,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 12, vertical: 6),
                                  decoration: BoxDecoration(
                                    color:
                                        Colors.black.withValues(alpha: 0.7),
                                    border: Border.all(
                                        color: const Color(0xFF333333)),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: const Row(
                                    children: [
                                      Icon(Icons.refresh_rounded,
                                          color: Colors.white, size: 12),
                                      SizedBox(width: 6),
                                      Text('DEĞİŞTİR',
                                          style: TextStyle(
                                              color: Colors.white,
                                              fontSize: 9,
                                              fontWeight: FontWeight.w700,
                                              letterSpacing: 1)),
                                    ],
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),

                      Padding(
                        padding: const EdgeInsets.fromLTRB(24, 16, 24, 40),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Cast durumu
                            _buildSection('CAST DURUMU', Row(
                              children: [
                                Expanded(
                                  child: GestureDetector(
                                    onTap: () =>
                                        setState(() => _isAvailable = true),
                                    child: _buildToggle(
                                        'Aktif / Projelere Açık', _isAvailable),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: GestureDetector(
                                    onTap: () =>
                                        setState(() => _isAvailable = false),
                                    child: _buildToggle(
                                        'Opsiyonlu / Meşgul', !_isAvailable),
                                  ),
                                ),
                              ],
                            )),

                            // Cinsiyet
                            _buildSection('KATEGORİ', Row(
                              children: _genderOptions.map((g) {
                                return Expanded(
                                  child: Padding(
                                    padding: const EdgeInsets.only(right: 8),
                                    child: GestureDetector(
                                      onTap: () =>
                                          setState(() => _gender = g),
                                      child: _buildToggle(g, _gender == g),
                                    ),
                                  ),
                                );
                              }).toList(),
                            )),

                            // Fiziksel kartela — tümü tıklanabilir seçici
                            _buildSection('FİZİKSEL KARTELA', Column(
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: _buildSelectField(
                                        label: 'YAŞ',
                                        value: _selectedAge != null
                                            ? '$_selectedAge yaş'
                                            : null,
                                        onTap: () => _showNumberPicker(
                                          'YAŞ', 0, 60, 'yaş', _selectedAge,
                                          (v) => setState(
                                              () => _selectedAge = v),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 16),
                                    Expanded(
                                      child: _buildSelectField(
                                        label: 'BOY (CM)',
                                        value: _selectedHeight != null
                                            ? '$_selectedHeight cm'
                                            : null,
                                        onTap: () => _showNumberPicker(
                                          'BOY', 45, 200, 'cm',
                                          _selectedHeight,
                                          (v) => setState(
                                              () => _selectedHeight = v),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 16),
                                    Expanded(
                                      child: _buildSelectField(
                                        label: 'KİLO (KG)',
                                        value: _selectedWeight != null
                                            ? '$_selectedWeight kg'
                                            : null,
                                        onTap: () => _showNumberPicker(
                                          'KİLO', 3, 100, 'kg',
                                          _selectedWeight,
                                          (v) => setState(
                                              () => _selectedWeight = v),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 24),
                                Row(
                                  children: [
                                    Expanded(
                                      child: _buildSelectField(
                                        label: 'GÖZ RENGİ',
                                        value: _selectedEyeColor,
                                        onTap: () => _showSingleSelectSheet(
                                          'GÖZ RENGİ', _eyeColorOptions,
                                          _selectedEyeColor,
                                          (v) => setState(
                                              () => _selectedEyeColor = v),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 16),
                                    Expanded(
                                      child: _buildSelectField(
                                        label: 'SAÇ RENGİ',
                                        value: _selectedHairColor,
                                        onTap: () => _showSingleSelectSheet(
                                          'SAÇ RENGİ', _hairColorOptions,
                                          _selectedHairColor,
                                          (v) => setState(
                                              () => _selectedHairColor = v),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            )),

                            // Yetenekler — çoklu seçim paneli
                            _buildSection('YETENEKLER & ÖZELLİKLER', Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (_skills.isNotEmpty) ...[
                                  Wrap(
                                    spacing: 8,
                                    runSpacing: 8,
                                    children: _skills
                                        .map((s) => _buildChip(s, () {
                                              setState(
                                                  () => _skills.remove(s));
                                            }))
                                        .toList(),
                                  ),
                                  const SizedBox(height: 16),
                                ],
                                GestureDetector(
                                  onTap: () => _showMultiSelectSheet(
                                    'YETENEKLER', _skillOptions, _skills,
                                    (v) => setState(() => _skills = v),
                                  ),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 14),
                                    decoration: BoxDecoration(
                                      border: Border.all(
                                          color: const Color(0xFF1A1A1A)),
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: const Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Icon(Icons.add_rounded,
                                            color: Color(0xFF555555), size: 16),
                                        SizedBox(width: 8),
                                        Text('YETENEK EKLE',
                                            style: TextStyle(
                                                color: Color(0xFF555555),
                                                fontSize: 11,
                                                letterSpacing: 2)),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            )),

                            // Diller — çoklu seçim paneli
                            _buildSection('YABANCI DİLLER', Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (_languages.isNotEmpty) ...[
                                  Wrap(
                                    spacing: 8,
                                    runSpacing: 8,
                                    children: _languages
                                        .map((l) => _buildChip(l, () {
                                              setState(
                                                  () => _languages.remove(l));
                                            }))
                                        .toList(),
                                  ),
                                  const SizedBox(height: 16),
                                ],
                                GestureDetector(
                                  onTap: () => _showMultiSelectSheet(
                                    'DİLLER', _languageOptions, _languages,
                                    (v) => setState(() => _languages = v),
                                  ),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 14),
                                    decoration: BoxDecoration(
                                      border: Border.all(
                                          color: const Color(0xFF1A1A1A)),
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: const Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Icon(Icons.add_rounded,
                                            color: Color(0xFF555555), size: 16),
                                        SizedBox(width: 8),
                                        Text('DİL EKLE',
                                            style: TextStyle(
                                                color: Color(0xFF555555),
                                                fontSize: 11,
                                                letterSpacing: 2)),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            )),

                            // Biyografi — serbest metin
                            _buildSection('SANATÇI NOTU / BİYOGRAFİ',
                                TextField(
                              controller: _bioController,
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 13,
                                  height: 1.6),
                              maxLines: 4,
                              cursorColor: Colors.white,
                              decoration: const InputDecoration(
                                hintText:
                                    'Projeler, eğitimler, ajans notları...',
                                hintStyle: TextStyle(
                                    color: Color(0xFF333333), fontSize: 13),
                                focusedBorder: UnderlineInputBorder(
                                    borderSide: BorderSide(
                                        color: Colors.white, width: 1)),
                                enabledBorder: UnderlineInputBorder(
                                    borderSide: BorderSide(
                                        color: Color(0xFF1C1C1C), width: 1)),
                                contentPadding:
                                    EdgeInsets.symmetric(vertical: 8),
                              ),
                            )),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                // Üst bar — gradient arkaplanlı
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.black.withValues(alpha: 0.8),
                          Colors.transparent
                        ],
                      ),
                    ),
                    padding: const EdgeInsets.fromLTRB(24, 48, 24, 24),
                    child: Row(
                      children: [
                        GestureDetector(
                          onTap: () => Navigator.pop(context),
                          child: Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.5),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.arrow_back_ios_rounded,
                                color: Colors.white, size: 16),
                          ),
                        ),
                        const SizedBox(width: 16),
                        const Text('ARTIST PROFILE',
                            style: TextStyle(
                                color: Colors.white,
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 4)),
                        const Spacer(),
                        GestureDetector(
                          onTap: _saving ? null : _save,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 8),
                            decoration: BoxDecoration(
                              color: _saving ? Colors.transparent : Colors.white,
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: _saving
                                ? const SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(
                                        color: Colors.white, strokeWidth: 1.5),
                                  )
                                : const Text('KAYDET',
                                    style: TextStyle(
                                        color: Colors.black,
                                        fontSize: 11,
                                        fontWeight: FontWeight.w900,
                                        letterSpacing: 2)),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildSection(String title, Widget child) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: const TextStyle(
                color: Color(0xFF444444),
                fontSize: 10,
                fontWeight: FontWeight.w700,
                letterSpacing: 3,
              )),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }

  // Tıklanabilir seçim alanı — yaş, boy, kilo, göz, saç için
  Widget _buildSelectField({
    required String label,
    required String? value,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style: const TextStyle(
                  color: Color(0xFF444444), fontSize: 11, letterSpacing: 1)),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(vertical: 10),
            decoration: const BoxDecoration(
              border: Border(
                  bottom: BorderSide(color: Color(0xFF1A1A1A), width: 1)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    value ?? 'Seçin',
                    style: TextStyle(
                      color: value != null
                          ? Colors.white
                          : const Color(0xFF333333),
                      fontSize: 14,
                      fontWeight: value != null
                          ? FontWeight.w500
                          : FontWeight.normal,
                    ),
                  ),
                ),
                const Icon(Icons.keyboard_arrow_down_rounded,
                    color: Color(0xFF444444), size: 16),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildToggle(String label, bool active) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      padding: const EdgeInsets.symmetric(vertical: 14),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: active ? Colors.white : Colors.transparent,
        border:
            Border.all(color: active ? Colors.white : const Color(0xFF1A1A1A)),
        borderRadius: BorderRadius.circular(2),
      ),
      child: Text(
        label.toUpperCase(),
        style: TextStyle(
          color: active ? Colors.black : const Color(0xFF555555),
          fontSize: 10,
          fontWeight: FontWeight.w800,
          letterSpacing: 1.5,
        ),
      ),
    );
  }

  Widget _buildChip(String label, VoidCallback onRemove) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFF0A0A0A),
        border: Border.all(color: const Color(0xFF1E1E1E)),
        borderRadius: BorderRadius.circular(2),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(label.toUpperCase(),
              style: const TextStyle(
                  color: Color(0xFF999999),
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.5)),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: onRemove,
            child: const Icon(Icons.close_rounded,
                color: Color(0xFF555555), size: 14),
          ),
        ],
      ),
    );
  }
}