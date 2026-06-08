import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'actor_detail_screen.dart';

class ActorsScreen extends StatefulWidget {
  const ActorsScreen({super.key});

  @override
  State<ActorsScreen> createState() => _ActorsScreenState();
}

class _ActorsScreenState extends State<ActorsScreen> {
  final _supabase = Supabase.instance.client;

  List<Map<String, dynamic>> _allActors = [];
  List<Map<String, dynamic>> _filteredActors = [];
  final TextEditingController _searchController = TextEditingController();
  bool _loading = true;

  String? _selectedGender;
  RangeValues _ageRange = const RangeValues(0, 18);
  RangeValues _heightRange = const RangeValues(40, 190);
  RangeValues _weightRange = const RangeValues(3, 100);
  String _selectedCity = '';
  List<String> _selectedSkills = [];
  bool? _selectedAvailability;

  final List<String> _turkiyeSehirleri = [
    'Adana', 'Adıyaman', 'Afyonkarahisar', 'Ağrı', 'Amasya', 'Ankara',
    'Antalya', 'Artvin', 'Aydın', 'Balıkesir', 'Bilecik', 'Bingöl',
    'Bitlis', 'Bolu', 'Burdur', 'Bursa', 'Çanakkale', 'Çankırı',
    'Çorum', 'Denizli', 'Diyarbakır', 'Edirne', 'Elazığ', 'Erzincan',
    'Erzurum', 'Eskişehir', 'Gaziantep', 'Giresun', 'Gümüşhane',
    'Hakkari', 'Hatay', 'Isparta', 'Mersin', 'İstanbul', 'İzmir',
    'Kars', 'Kastamonu', 'Kayseri', 'Kırklareli', 'Kırşehir', 'Kocaeli',
    'Konya', 'Kütahya', 'Malatya', 'Manisa', 'Kahramanmaraş', 'Mardin',
    'Muğla', 'Muş', 'Nevşehir', 'Niğde', 'Ordu', 'Rize', 'Sakarya',
    'Samsun', 'Siirt', 'Sinop', 'Sivas', 'Tekirdağ', 'Tokat',
    'Trabzon', 'Tunceli', 'Şanlıurfa', 'Uşak', 'Van', 'Yozgat',
    'Zonguldak', 'Aksaray', 'Bayburt', 'Karaman', 'Kırıkkale', 'Batman',
    'Şırnak', 'Bartın', 'Ardahan', 'Iğdır', 'Yalova', 'Karabük',
    'Kilis', 'Osmaniye', 'Düzce',
  ];

  final List<String> _skillOptions = [
    'Dans', 'Yüzme', 'Müzik', 'Spor', 'Ehliyet', 'At Binme',
    'Dövüş', 'Akrobasi', 'Şarkı', 'Enstrüman',
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadActors());
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadActors() async {
    try {
    final data = await _supabase
    .from('actors')
    .select('*, profiles(full_name, city, phone)');
      if (!mounted) return;
      setState(() {
        _allActors = List<Map<String, dynamic>>.from(data);
        _applyFilters();
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _loading = false);
    }
  }

  void _applyFilters() {
    final query = _searchController.text.toLowerCase().trim();

    setState(() {
      _filteredActors = _allActors.where((actor) {
        final profile = actor['profiles'] as Map<String, dynamic>?;
        final name = (profile?['full_name'] ?? '').toString().toLowerCase();
        final city = (profile?['city'] ?? '').toString().toLowerCase();
        final age = actor['age'] as int?;
        final gender = (actor['gender'] ?? '').toString().toLowerCase();
        final isAvailable = actor['is_available'] as bool?;
        final rawSkills = actor['skills'];
        final skills = rawSkills is List
            ? rawSkills.map((e) => e.toString().toLowerCase()).toList()
            : <String>[];

        if (query.isNotEmpty) {
          final matchesSearch = name.contains(query) ||
              city.contains(query) ||
              skills.any((s) => s.contains(query));
          if (!matchesSearch) return false;
        }

        if (_selectedGender != null) {
          if (!gender.contains(_selectedGender!.toLowerCase())) return false;
        }

        if (age != null && (_ageRange.start > 0 || _ageRange.end < 18)) {
          if (age < _ageRange.start || age > _ageRange.end) return false;
        }

        if (_selectedSkills.isNotEmpty) {
          final hasSkill = _selectedSkills.any((selected) =>
              skills.any((s) => s.contains(selected.toLowerCase())));
          if (!hasSkill) return false;
        }

        if (_selectedAvailability != null) {
          if (isAvailable != _selectedAvailability) return false;
        }

        if (_selectedCity.isNotEmpty) {
          if (!city.contains(_selectedCity.toLowerCase())) return false;
        }

        final heightCm = actor['height_cm'] as int?;
        final weightKg = actor['weight_kg'] as int?;

        if (heightCm != null && (_heightRange.start > 40 || _heightRange.end < 190)) {
          if (heightCm < _heightRange.start || heightCm > _heightRange.end) return false;
        }

        if (weightKg != null && (_weightRange.start > 3 || _weightRange.end < 100)) {
          if (weightKg < _weightRange.start || weightKg > _weightRange.end) return false;
        }

        return true;
      }).toList();
    });
  }

  void _showFilterPanel() {
    String? tempGender = _selectedGender;
    RangeValues tempAge = _ageRange;
    RangeValues tempHeight = _heightRange;
    RangeValues tempWeight = _weightRange;
    String tempCity = _selectedCity;
    List<String> tempSkills = List.from(_selectedSkills);
    bool? tempAvailability = _selectedAvailability;

    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF0f0f0f),
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return DraggableScrollableSheet(
              initialChildSize: 0.85,
              maxChildSize: 0.95,
              minChildSize: 0.5,
              expand: false,
              builder: (context, scrollController) {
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
                          const Text(
                            'FİLTRELE',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 4,
                            ),
                          ),
                          const Spacer(),
                          GestureDetector(
                            onTap: () {
                              setModalState(() {
                                tempGender = null;
                                tempAge = const RangeValues(0, 18);
                                tempHeight = const RangeValues(40, 190);
                                tempWeight = const RangeValues(3, 100);
                                tempCity = '';
                                tempSkills = [];
                                tempAvailability = null;
                              });
                            },
                            child: const Text(
                              'Temizle',
                              style: TextStyle(
                                color: Color(0xFFBBBBBB),
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Divider(color: Color(0xFF1a1a1a), height: 24),
                    Expanded(
                      child: ListView(
                        controller: scrollController,
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        children: [
                          _filterSectionTitle('CİNSİYET'),
                          const SizedBox(height: 12),
                          Row(
                            children: ['Erkek', 'Kadın', 'Diğer'].map((g) {
                              final selected = tempGender == g;
                              return Padding(
                                padding: const EdgeInsets.only(right: 8),
                                child: GestureDetector(
                                  onTap: () => setModalState(() {
                                    tempGender = selected ? null : g;
                                  }),
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 150),
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 16, vertical: 8),
                                    decoration: BoxDecoration(
                                      color: selected
                                          ? Colors.white
                                          : Colors.transparent,
                                      border: Border.all(
                                        color: selected
                                            ? Colors.white
                                            : const Color(0xFF222222),
                                      ),
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: Text(
                                      g,
                                      style: TextStyle(
                                        color: selected
                                            ? Colors.black
                                            : const Color(0xFFCCCCCC),
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            }).toList(),
                          ),

                          const SizedBox(height: 28),
                          _filterSectionTitle('YAŞ ARALIĞI'),
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                '${tempAge.start.round()} yaş',
                                style: const TextStyle(
                                    color: Color(0xFFCCCCCC), fontSize: 13),
                              ),
                              Text(
                                '${tempAge.end.round()} yaş',
                                style: const TextStyle(
                                    color: Color(0xFFCCCCCC), fontSize: 13),
                              ),
                            ],
                          ),
                          SliderTheme(
                            data: SliderThemeData(
                              activeTrackColor: Colors.white,
                              inactiveTrackColor: const Color(0xFF222222),
                              thumbColor: Colors.white,
                              overlayColor:
                                  Colors.white.withValues(alpha: 0.1),
                              trackHeight: 1,
                            ),
                            child: RangeSlider(
                              values: tempAge,
                              min: 0,
                              max: 18,
                              divisions: 18,
                              labels: RangeLabels(
                                tempAge.start.round().toString(),
                                tempAge.end.round().toString(),
                              ),
                              onChanged: (v) =>
                                  setModalState(() => tempAge = v),
                            ),
                          ),

                          const SizedBox(height: 28),
                          _filterSectionTitle('DURUM'),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              _availabilityChip(
                                label: 'Müsait',
                                value: true,
                                selected: tempAvailability == true,
                                onTap: () => setModalState(() {
                                  tempAvailability =
                                      tempAvailability == true ? null : true;
                                }),
                              ),
                              const SizedBox(width: 8),
                              _availabilityChip(
                                label: 'Meşgul',
                                value: false,
                                selected: tempAvailability == false,
                                onTap: () => setModalState(() {
                                  tempAvailability =
                                      tempAvailability == false ? null : false;
                                }),
                              ),
                            ],
                          ),

                          const SizedBox(height: 28),
                          _filterSectionTitle('ŞEHİR'),
                          const SizedBox(height: 12),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 14),
                            decoration: BoxDecoration(
                              border: Border.all(color: const Color(0xFF222222)),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: DropdownButtonHideUnderline(
                              child: DropdownButton<String>(
                                value: tempCity.isEmpty ? null : tempCity,
                                hint: const Text(
                                  'Şehir seçin',
                                  style: TextStyle(color: Color(0xFF888888), fontSize: 13),
                                ),
                                dropdownColor: const Color(0xFF1a1a1a),
                                icon: const Icon(Icons.keyboard_arrow_down_rounded,
                                    color: Color(0xFF888888)),
                                isExpanded: true,
                                style: const TextStyle(color: Colors.white, fontSize: 13),
                                items: [
                                  const DropdownMenuItem<String>(
                                    value: '',
                                    child: Text('Tümü', style: TextStyle(color: Color(0xFF888888))),
                                  ),
                                  ..._turkiyeSehirleri.map((city) => DropdownMenuItem<String>(
                                    value: city,
                                    child: Text(city),
                                  )),
                                ],
                                onChanged: (val) => setModalState(() {
                                  tempCity = val ?? '';
                                }),
                              ),
                            ),
                          ),

                          const SizedBox(height: 28),
                          _filterSectionTitle('BOY ARALIĞI'),
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                '${tempHeight.start.round()} cm',
                                style: const TextStyle(
                                    color: Color(0xFFCCCCCC), fontSize: 13),
                              ),
                              Text(
                                '${tempHeight.end.round()} cm',
                                style: const TextStyle(
                                    color: Color(0xFFCCCCCC), fontSize: 13),
                              ),
                            ],
                          ),
                          SliderTheme(
                            data: SliderThemeData(
                              activeTrackColor: Colors.white,
                              inactiveTrackColor: const Color(0xFF222222),
                              thumbColor: Colors.white,
                              overlayColor: Colors.white.withValues(alpha: 0.1),
                              trackHeight: 1,
                            ),
                            child: RangeSlider(
                              values: tempHeight,
                              min: 40,
                              max: 190,
                              divisions: 150,
                              labels: RangeLabels(
                                tempHeight.start.round().toString(),
                                tempHeight.end.round().toString(),
                              ),
                              onChanged: (v) =>
                                  setModalState(() => tempHeight = v),
                            ),
                          ),

                          const SizedBox(height: 28),
                          _filterSectionTitle('KİLO ARALIĞI'),
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                '${tempWeight.start.round()} kg',
                                style: const TextStyle(
                                    color: Color(0xFFCCCCCC), fontSize: 13),
                              ),
                              Text(
                                '${tempWeight.end.round()} kg',
                                style: const TextStyle(
                                    color: Color(0xFFCCCCCC), fontSize: 13),
                              ),
                            ],
                          ),
                          SliderTheme(
                            data: SliderThemeData(
                              activeTrackColor: Colors.white,
                              inactiveTrackColor: const Color(0xFF222222),
                              thumbColor: Colors.white,
                              overlayColor: Colors.white.withValues(alpha: 0.1),
                              trackHeight: 1,
                            ),
                            child: RangeSlider(
                              values: tempWeight,
                              min: 3,
                              max: 100,
                              divisions: 97,
                              labels: RangeLabels(
                                tempWeight.start.round().toString(),
                                tempWeight.end.round().toString(),
                              ),
                              onChanged: (v) =>
                                  setModalState(() => tempWeight = v),
                            ),
                          ),

                          const SizedBox(height: 28),
                          _filterSectionTitle('YETENEKLER'),
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: _skillOptions.map((skill) {
                              final selected = tempSkills.contains(skill);
                              return GestureDetector(
                                onTap: () => setModalState(() {
                                  if (selected) {
                                    tempSkills.remove(skill);
                                  } else {
                                    tempSkills.add(skill);
                                  }
                                }),
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 150),
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 14, vertical: 8),
                                  decoration: BoxDecoration(
                                    color: selected
                                        ? Colors.white
                                        : Colors.transparent,
                                    border: Border.all(
                                      color: selected
                                          ? Colors.white
                                          : const Color(0xFF222222),
                                    ),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Text(
                                    skill,
                                    style: TextStyle(
                                      color: selected
                                          ? Colors.black
                                          : const Color(0xFFCCCCCC),
                                      fontSize: 13,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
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
                            setState(() {
                              _selectedGender = tempGender;
                              _ageRange = tempAge;
                              _heightRange = tempHeight;
                              _weightRange = tempWeight;
                              _selectedCity = tempCity;
                              _selectedSkills = tempSkills;
                              _selectedAvailability = tempAvailability;
                            });
                            _applyFilters();
                            Navigator.pop(context);
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: Colors.black,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(6),
                            ),
                            elevation: 0,
                          ),
                          child: Text(
                            'FİLTRELERİ UYGULA'
                            '${_activeFilterCount(tempGender, tempSkills, tempAvailability, tempCity, tempHeight, tempWeight) > 0 ? ' (${_activeFilterCount(tempGender, tempSkills, tempAvailability, tempCity, tempHeight, tempWeight)})' : ''}',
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

  int _activeFilterCount(
      String? gender, List<String> skills, bool? availability,
      String city, RangeValues height, RangeValues weight) {
    int count = 0;
    if (gender != null) count++;
    if (skills.isNotEmpty) count++;
    if (availability != null) count++;
    if (city.isNotEmpty) count++;
    if (height.start > 40 || height.end < 190) count++;
    if (weight.start > 3 || weight.end < 100) count++;
    return count;
  }

  int get _totalActiveFilters {
    int count = 0;
    if (_selectedGender != null) count++;
    if (_selectedSkills.isNotEmpty) count++;
    if (_selectedAvailability != null) count++;
    if (_selectedCity.isNotEmpty) count++;
    if (_heightRange.start > 40 || _heightRange.end < 190) count++;
    if (_weightRange.start > 3 || _weightRange.end < 100) count++;
    return count;
  }

  Widget _filterSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        color: Color(0xFFAAAAAA),
        fontSize: 10,
        letterSpacing: 3,
        fontWeight: FontWeight.w700,
      ),
    );
  }

  Widget _availabilityChip({
    required String label,
    required bool value,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? Colors.white : Colors.transparent,
          border: Border.all(
            color:
                selected ? Colors.white : const Color(0xFF222222),
          ),
          borderRadius: BorderRadius.circular(4),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? Colors.black : const Color(0xFF666666),
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF080808),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: const Icon(Icons.arrow_back_ios_rounded,
                        color: Colors.white, size: 18),
                  ),
                  const SizedBox(width: 16),
                  const Text('OYUNCULAR',
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 4)),
                  const Spacer(),
                  // — Filtre butonu (güncellendi) —
                  GestureDetector(
                    onTap: _showFilterPanel,
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 10),
                          decoration: BoxDecoration(
                            color: Colors.transparent,
                            border: Border.all(
                              color: const Color(0xFF444444),
                              width: 1.5,
                            ),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Row(
                            children: [
                              Icon(Icons.tune_rounded,
                                  size: 16,
                                  color: Color(0xFFCCCCCC)),
                              SizedBox(width: 8),
                              Text(
                                'Filtrele',
                                style: TextStyle(
                                  color: Color(0xFFCCCCCC),
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (_totalActiveFilters > 0)
                          Positioned(
                            top: -6,
                            right: -6,
                            child: Container(
                              width: 18,
                              height: 18,
                              decoration: const BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                              ),
                              child: Center(
                                child: Text(
                                  '$_totalActiveFilters',
                                  style: const TextStyle(
                                    color: Colors.black,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Container(
                decoration: BoxDecoration(
                    color: const Color(0xFF111111),
                    border: Border.all(color: const Color(0xFF1a1a1a)),
                    borderRadius: BorderRadius.circular(10)),
                child: TextField(
                  controller: _searchController,
                  onChanged: (_) => _applyFilters(),
                  style:
                      const TextStyle(color: Colors.white, fontSize: 14),
                  decoration: const InputDecoration(
                    hintText: 'İsim, yetenek, şehir...',
                    hintStyle: TextStyle(
                        color: Color.fromARGB(255, 165, 158, 158), fontSize: 14),
                    prefixIcon: Icon(Icons.search_rounded,
                        color: Color.fromARGB(255, 165, 158, 158), size: 20),
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              ),
            ),
            if (_totalActiveFilters > 0) ...[
              const SizedBox(height: 12),
              SizedBox(
                height: 28,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  children: [
                    if (_selectedGender != null)
                      _activeFilterTag(_selectedGender!, () {
                        setState(() => _selectedGender = null);
                        _applyFilters();
                      }),
                    if (_selectedAvailability != null)
                      _activeFilterTag(
                        _selectedAvailability! ? 'Müsait' : 'Meşgul',
                        () {
                          setState(() => _selectedAvailability = null);
                          _applyFilters();
                        },
                      ),
                    if (_selectedCity.isNotEmpty)
                      _activeFilterTag(_selectedCity, () {
                        setState(() => _selectedCity = '');
                        _applyFilters();
                      }),
                    ..._selectedSkills.map((s) =>
                        _activeFilterTag(s, () {
                          setState(() => _selectedSkills.remove(s));
                          _applyFilters();
                        })),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  '${_filteredActors.length} oyuncu',
                  style: const TextStyle(
                      color: Color(0xFF444444), fontSize: 11),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: _loading
                  ? const Center(
                      child: CircularProgressIndicator(
                          color: Colors.white, strokeWidth: 1))
                  : _filteredActors.isEmpty
                      ? const Center(
                          child: Text('Sonuç bulunamadı',
                              style:
                                  TextStyle(color: Color(0xFF444444))))
                      : ListView.builder(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 24),
                          itemCount: _filteredActors.length,
                          itemBuilder: (context, index) {
                            final actor = _filteredActors[index];
                            final profile = actor['profiles']
                                as Map<String, dynamic>?;
                            final name =
                                profile?['full_name']?.toString() ??
                                    'İsimsiz';
                            final city =
                                profile?['city']?.toString() ?? '';
                            final photoUrl =
                                actor['photo_url']?.toString();
                            final age = actor['age'] as int?;
                            final heightCm = actor['height_cm'] as int?;
                            final weightKg = actor['weight_kg'] as int?;
                            final isAvailable =
                                actor['is_available'] as bool? ?? true;
                            final skills = List<String>.from(
                                actor['skills'] ?? []);

                            final initials = name
                                .split(' ')
                                .where((e) => e.isNotEmpty)
                                .map((e) => e[0])
                                .take(2)
                                .join()
                                .toUpperCase();

                            return GestureDetector(
                              onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (_) => ActorDetailScreen(
                                        actor: actor)),
                              ).then((_) => _loadActors()),
                              child: Container(
                                margin:
                                    const EdgeInsets.only(bottom: 10),
                                padding: const EdgeInsets.all(14),
                                decoration: BoxDecoration(
                                    color: const Color(0xFF0f0f0f),
                                    border: Border.all(
                                        color: const Color(0xFF181818)),
                                    borderRadius:
                                        BorderRadius.circular(14)),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 60,
                                      height: 72,
                                      decoration: BoxDecoration(
                                          color: const Color(0xFF1a1a1a),
                                          borderRadius:
                                              BorderRadius.circular(10)),
                                      child: ClipRRect(
                                        borderRadius:
                                            BorderRadius.circular(10),
                                        child: (photoUrl != null &&
                                                photoUrl.isNotEmpty)
                                            ? Image.network(
                                                photoUrl,
                                                fit: BoxFit.cover,
                                                errorBuilder: (_,
                                                        __,
                                                        ___) =>
                                                    Center(
                                                      child: Text(
                                                          initials,
                                                          style: const TextStyle(
                                                              color: Color(
                                                                  0xFF555555),
                                                              fontSize:
                                                                  18)),
                                                    ),
                                              )
                                            : Center(
                                                child: Text(initials,
                                                    style: const TextStyle(
                                                        color: Color(
                                                            0xFF555555),
                                                        fontSize: 18)),
                                              ),
                                      ),
                                    ),
                                    const SizedBox(width: 14),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: [
                                              Expanded(
                                                child: Text(name,
                                                    style: const TextStyle(
                                                        color: Colors.white,
                                                        fontSize: 15,
                                                        fontWeight:
                                                            FontWeight
                                                                .w700)),
                                              ),
                                              Container(
                                                width: 7,
                                                height: 7,
                                                decoration: BoxDecoration(
                                                  color: isAvailable
                                                      ? const Color(
                                                          0xFF4a9a4a)
                                                      : const Color(
                                                          0xFF9a4a4a),
                                                  shape: BoxShape.circle,
                                                ),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 4),
                                          if (age != null ||
                                              city.isNotEmpty)
                                            Text(
                                              [
                                                if (age != null)
                                                  '$age yaş',
                                                if (city.isNotEmpty)
                                                  city,
                                              ].join(' • '),
                                              style: const TextStyle(
                                                  color:
                                                      Color(0xFF555555),
                                                  fontSize: 12),
                                            ),
                                          const SizedBox(height: 3),
                                          if (heightCm != null ||
                                              weightKg != null)
                                            Text(
                                              [
                                                if (heightCm != null)
                                                  '$heightCm cm',
                                                if (weightKg != null)
                                                  '$weightKg kg',
                                              ].join(' • '),
                                              style: const TextStyle(
                                                  color:
                                                      Color(0xFF444444),
                                                  fontSize: 12),
                                            ),
                                          if (skills.isNotEmpty) ...[
                                            const SizedBox(height: 8),
                                            Wrap(
                                              spacing: 5,
                                              runSpacing: 4,
                                              children: skills
                                                  .take(3)
                                                  .map((s) => Container(
                                                        padding: const EdgeInsets
                                                            .symmetric(
                                                            horizontal:
                                                                8,
                                                            vertical: 3),
                                                        decoration:
                                                            BoxDecoration(
                                                          border: Border.all(
                                                              color: const Color(
                                                                  0xFF1e1e1e)),
                                                          borderRadius:
                                                              BorderRadius
                                                                  .circular(
                                                                      3),
                                                        ),
                                                        child: Text(s,
                                                            style: const TextStyle(
                                                                color: Color(
                                                                    0xFF666666),
                                                                fontSize:
                                                                    11)),
                                                      ))
                                                  .toList(),
                                            ),
                                          ],
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _activeFilterTag(String label, VoidCallback onRemove) {
    return Container(
      margin: const EdgeInsets.only(right: 6),
      padding:
          const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFF1a1a1a),
        border: Border.all(color: const Color(0xFF333333)),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(label,
              style: const TextStyle(
                  color: Colors.white, fontSize: 11)),
          const SizedBox(width: 6),
          GestureDetector(
            onTap: onRemove,
            child: const Icon(Icons.close_rounded,
                color: Color(0xFF666666), size: 12),
          ),
        ],
      ),
    );
  }
}