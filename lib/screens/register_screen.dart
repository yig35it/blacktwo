import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/auth_service.dart';
import 'login_screen.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();

  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _nameController = TextEditingController();
  final _cityController = TextEditingController();
  final _phoneController = TextEditingController();
  
  final _nameFocusNode = FocusNode();
  final _emailFocusNode = FocusNode();
  final _passwordFocusNode = FocusNode();
  final _phoneFocusNode = FocusNode();
  final _cityFocusNode = FocusNode();

  String _selectedRole = 'actor';
  bool _loading = false;
  bool _obscurePassword = true;
  final _authService = AuthService();
  
  String? _currentSelectedCity;

  final List<String> _sehirler = [
    'Adana', 'Adıyaman', 'Afyonkarahisar', 'Ağrı', 'Amasya', 'Ankara', 'Antalya', 'Artvin', 'Aydın', 'Balıkesir',
    'Bilecik', 'Bingöl', 'Bitlis', 'Bolu', 'Burdur', 'Bursa', 'Çanakkale', 'Çankırı', 'Çorum', 'Denizli',
    'Diyarbakır', 'Edirne', 'Elazığ', 'Erzincan', 'Erzurum', 'Eskişehir', 'Gaziantep', 'Giresun', 'Gümüşhane', 'Hakkari',
    'Hatay', 'Isparta', 'Mersin', 'İstanbul', 'İzmir', 'Kars', 'Kastamonu', 'Kayseri', 'Kırklareli', 'Kırşehir',
    'Kocaeli', 'Konya', 'Kütahya', 'Malatya', 'Manisa', 'Kahramanmaraş', 'Mardin', 'Muğla', 'Muş', 'Nevşehir',
    'Niğde', 'Ordu', 'Rize', 'Sakarya', 'Samsun', 'Siirt', 'Sinop', 'Sivas', 'Tekirdağ', 'Tokat',
    'Trabzon', 'Tunceli', 'Şanlıurfa', 'Uşak', 'Van', 'Yozgat', 'Zonguldak', 'Aksaray', 'Bayburt', 'Karaman',
    'Kırıkkale', 'Batman', 'Şırnak', 'Bartın', 'Ardahan', 'Iğdır', 'Yalova', 'Karabük', 'Kilis', 'Osmaniye', 'Düzce'
  ];

  @override
  void initState() {
    super.initState();
    _nameFocusNode.addListener(_onFocusChange);
    _emailFocusNode.addListener(_onFocusChange);
    _passwordFocusNode.addListener(_onFocusChange);
    _phoneFocusNode.addListener(_onFocusChange);
    _cityFocusNode.addListener(_onFocusChange);
  }

  void _onFocusChange() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  void dispose() {
    _nameFocusNode.removeListener(_onFocusChange);
    _emailFocusNode.removeListener(_onFocusChange);
    _passwordFocusNode.removeListener(_onFocusChange);
    _phoneFocusNode.removeListener(_onFocusChange);
    _cityFocusNode.removeListener(_onFocusChange);

    _emailController.dispose();
    _passwordController.dispose();
    _nameController.dispose();
    _cityController.dispose();
    _phoneController.dispose();
    
    _nameFocusNode.dispose();
    _emailFocusNode.dispose();
    _passwordFocusNode.dispose();
    _phoneFocusNode.dispose();
    _cityFocusNode.dispose();
    super.dispose();
  }

  void _showCustomSnackBar({required String message, required bool isSuccess}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: GoogleFonts.inter(
            fontSize: 13, 
            color: isSuccess ? Colors.white : const Color(0xFFFFDCDC), 
            fontWeight: FontWeight.w400
          ),
        ),
        backgroundColor: isSuccess ? const Color(0xFF0C2411) : const Color(0xFF1C0505),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(
            color: isSuccess ? Colors.green : Colors.red.withValues(alpha: 0.3), 
            width: isSuccess ? 0.5 : 1
          ),
        ),
      ),
    );
  }

  Future<void> _register() async {
    FocusScope.of(context).unfocus();

    if (!_formKey.currentState!.validate()) {
      _showCustomSnackBar(message: 'Lütfen zorunlu alanları eksiksiz doldurun.', isSuccess: false);
      return;
    }

    setState(() => _loading = true);
    try {
      await _authService.signUp(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
        fullName: _nameController.text.trim(),
        role: _selectedRole,
        city: _cityController.text.trim(),
        phone: _phoneController.text.trim(),
      );
      if (mounted) {
        _showCustomSnackBar(
          message: 'Kayıt başarılı! Lütfen e-posta adresinize gönderilen onay linkine tıklayın.', 
          isSuccess: true
        );
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const LoginScreen()),
        );
      }
    } catch (e) {
      if (mounted) {
        String mesaj = 'Bir hata oluştu, tekrar deneyin.';
        final hata = e.toString();

        if (hata.contains('over_email_send_rate_limit') || hata.contains('rate limit exceeded')) {
          mesaj = 'Çok fazla deneme yapıldı. Lütfen 30 dakika sonra tekrar deneyin.';
        } else if (hata.contains('user_already_exists') || hata.contains('User already registered')) {
          mesaj = 'Bu e-posta adresi zaten kayıtlı. Giriş yapmayı deneyin.';
        } else if (hata.contains('invalid_email')) {
          mesaj = 'Geçersiz e-posta adresi.';
        } else if (hata.contains('weak_password') || hata.contains('Password should be at least') || hata.contains('length')) {
          mesaj = 'Şifre en az 6 karakter olmalıdır.';
        } else if (hata.contains('SocketException') || hata.contains('network')) {
          mesaj = 'İnternet bağlantısı kurulamadı.';
        }

        _showCustomSnackBar(message: mesaj, isSuccess: false);
      }
    }
    setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        backgroundColor: const Color(0xFF000000),
        resizeToAvoidBottomInset: true,
        appBar: AppBar(
          backgroundColor: const Color(0xFF000000),
          elevation: 0,
          iconTheme: const IconThemeData(color: Colors.white),
          title: Text(
            'STUDIOYA KATIL',
            style: GoogleFonts.cinzel(
              color: Colors.white,
              fontSize: 14,
              letterSpacing: 4,
              fontWeight: FontWeight.w500,
            ),
          ),
          centerTitle: true,
        ),
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              physics: const ClampingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 36, vertical: 16),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Text(
                      'HESAP OLUŞTUR',
                      style: GoogleFonts.cinzel(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w400,
                        letterSpacing: 6,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Studio Black Two topluluğuna adım atın.',
                      style: GoogleFonts.inter(
                        color: const Color.fromARGB(255, 255, 0, 0),
                        fontSize: 12,
                        fontWeight: FontWeight.w300,
                      ),
                    ),
                    const SizedBox(height: 36),
                    
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Padding(
                        padding: const EdgeInsets.only(left: 12, bottom: 10),
                        child: Text(
                          'HESAP TÜRÜ',
                          style: GoogleFonts.cinzel(
                            color: Colors.grey.shade600,
                            fontSize: 10,
                            letterSpacing: 2,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: GestureDetector(
                            onTap: () => setState(() => _selectedRole = 'actor'),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              decoration: BoxDecoration(
                                color: _selectedRole == 'actor' ? Colors.white : const Color(0xFF0D0D0D),
                                borderRadius: BorderRadius.circular(30),
                                border: Border.all(
                                  color: _selectedRole == 'actor' 
                                      ? Colors.white 
                                      : Colors.white.withValues(alpha: 0.08),
                                ),
                              ),
                              child: Center(
                                child: Text(
                                  'OYUNCU',
                                  style: GoogleFonts.cinzel(
                                    color: _selectedRole == 'actor' ? Colors.black : Colors.grey.shade600,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    letterSpacing: 2,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: GestureDetector(
                            onTap: () => setState(() => _selectedRole = 'director'),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              decoration: BoxDecoration(
                                color: _selectedRole == 'director' ? Colors.white : const Color(0xFF0D0D0D),
                                borderRadius: BorderRadius.circular(30),
                                border: Border.all(
                                  color: _selectedRole == 'director' 
                                      ? Colors.white 
                                      : Colors.white.withValues(alpha: 0.08),
                                ),
                              ),
                              child: Center(
                                child: Text(
                                  'DİREKTÖR',
                                  style: GoogleFonts.cinzel(
                                    color: _selectedRole == 'director' ? Colors.black : Colors.grey.shade600,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    letterSpacing: 2,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    
                    const SizedBox(height: 24),
                    
                    _buildPremiumField(_nameController, _nameFocusNode, 'AD SOYAD', false),
                    const SizedBox(height: 16),
                    _buildPremiumField(_emailController, _emailFocusNode, 'E-POSTA ADRESİ', false),
                    const SizedBox(height: 16),
                    _buildPremiumField(_passwordController, _passwordFocusNode, 'ŞİFRE', true),
                    const SizedBox(height: 16),
                    _buildPremiumField(_phoneController, _phoneFocusNode, 'TELEFON NUMARASI', false),
                    
                    const SizedBox(height: 16),
                    
                    Focus(
  focusNode: _cityFocusNode,
  child: DropdownButtonFormField<String>(
    dropdownColor: const Color(0xFF0D0D0D),
    initialValue: _currentSelectedCity,
    // Menü açıldığında öğelerin ortalı görünmesi için:
    alignment: Alignment.center,
    // Seçilen öğenin ortalı görünmesi için:
    isExpanded: true,
    hint: Center(
      child: Text(
        'ŞEHİR SEÇİN',
        style: GoogleFonts.cinzel(
          color: Colors.grey.shade400,
          fontSize: 10,
          letterSpacing: 3,
          fontWeight: FontWeight.w500,
        ),
      ),
    ),
    validator: (value) => (value == null || value.isEmpty) ? '' : null,
    style: GoogleFonts.inter(
      color: Colors.white,
      fontSize: 14,
      letterSpacing: 1,
      fontWeight: FontWeight.w300,
    ),
    decoration: InputDecoration(
      contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 18),
      filled: true,
      fillColor: const Color(0xFF0D0D0D),
      errorStyle: const TextStyle(height: 0),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(30),
        borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.08)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(30),
        borderSide: BorderSide(color: _cityFocusNode.hasFocus ? Colors.white : Colors.white.withValues(alpha: 0.08)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(30),
        borderSide: const BorderSide(color: Colors.white, width: 1),
      ),
    ),
    icon: Padding(
      padding: const EdgeInsets.only(right: 12),
      child: Icon(Icons.keyboard_arrow_down_rounded, color: Colors.grey.shade700, size: 20),
    ),
    items: _sehirler.map((city) => DropdownMenuItem(
      value: city,
      child: Center( // Metni ortalar
        child: Text(
          city.toUpperCase(),
          textAlign: TextAlign.center, // Metin kutusu içinde ortalar
          style: GoogleFonts.inter(letterSpacing: 1, color: Colors.white),
        ),
      ),
    )).toList(),
    onChanged: (val) {
      if (val != null) {
        setState(() {
          _currentSelectedCity = val;
          _cityController.text = val;
        });
      }
    },
  ),
),
                    
                    const SizedBox(height: 36),
                    
                    SizedBox(
                      width: double.infinity,
                      height: 54,
                      child: ElevatedButton(
                        onPressed: _loading ? null : _register,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: Colors.black,
                          disabledBackgroundColor: Colors.grey.shade900,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30),
                          ),
                        ),
                        child: _loading
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  color: Colors.black,
                                  strokeWidth: 2,
                                ),
                              )
                            : Padding(
                                padding: const EdgeInsets.only(left: 4),
                                child: Text(
                                  'KAYDI TAMAMLA',
                                  style: GoogleFonts.cinzel(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    letterSpacing: 4,
                                  ),
                                ),
                              ),
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPremiumField(TextEditingController controller, FocusNode focusNode, String hint, bool obscure) {
    TextInputType keyboardType = TextInputType.text;
    if (hint == 'TELEFON NUMARASI') {
      keyboardType = TextInputType.phone;
    } else if (hint == 'E-POSTA ADRESİ') {
      keyboardType = TextInputType.emailAddress;
    }

    return TextFormField(
      controller: controller,
      focusNode: focusNode,
      obscureText: obscure ? _obscurePassword : false,
      textAlign: TextAlign.center,
      style: GoogleFonts.inter(
        color: Colors.white,
        fontSize: 14,
        letterSpacing: (obscure && _obscurePassword) ? 4 : (hint == 'ŞİFRE' ? 2 : 1),
        fontWeight: FontWeight.w300,
      ),
      keyboardType: keyboardType,
      textInputAction: hint == 'TELEFON NUMARASI' ? TextInputAction.done : TextInputAction.next,
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return '';
        }
        if (hint == 'E-POSTA ADRESİ' && !value.contains('@')) {
          return '';
        }
        if (hint == 'ŞİFRE' && value.trim().length < 6) {
          return '';
        }
        return null;
      },
      decoration: InputDecoration(
        contentPadding: const EdgeInsets.symmetric(vertical: 18, horizontal: 24),
        hintText: focusNode.hasFocus ? '' : hint,
        hintStyle: GoogleFonts.cinzel(
          color: Colors.grey.shade400,
          fontSize: 10,
          letterSpacing: 3,
          fontWeight: FontWeight.w500,
        ),
        filled: true,
        fillColor: const Color(0xFF0D0D0D),
        errorStyle: const TextStyle(height: 0),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(30),
          borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.08)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(30),
          borderSide: BorderSide(color: focusNode.hasFocus ? Colors.white : Colors.white.withValues(alpha: 0.08)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(30),
          borderSide: const BorderSide(color: Colors.white, width: 1),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(30),
          borderSide: BorderSide(color: Colors.red.withValues(alpha: 0.5), width: 1),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(30),
          borderSide: const BorderSide(color: Colors.red, width: 1),
        ),
        suffixIcon: obscure 
            ? Padding(
                padding: const EdgeInsets.only(right: 12),
                child: IconButton(
                  icon: Icon(
                    _obscurePassword ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                    color: Colors.grey.shade600,
                    size: 18
                  ),
                  onPressed: () {
                    setState(() {
                      _obscurePassword = !_obscurePassword;
                    });
                  },
                )
              )
            : null,
      ),
    );
  }
}