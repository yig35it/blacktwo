import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'register_screen.dart';
import 'home_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  
  final _emailFocusNode = FocusNode();
  final _passwordFocusNode = FocusNode();

  bool _loading = false;
  bool _obscurePassword = true;
  String? _errorMessage;
  bool _showResendButton = false;

  @override
  void initState() {
    super.initState();
    _emailFocusNode.addListener(_onFocusChange);
    _passwordFocusNode.addListener(_onFocusChange);
  }

  void _onFocusChange() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  void dispose() {
    _emailFocusNode.removeListener(_onFocusChange);
    _passwordFocusNode.removeListener(_onFocusChange);
    _emailController.dispose();
    _passwordController.dispose();
    _emailFocusNode.dispose();
    _passwordFocusNode.dispose();
    super.dispose();
  }

  // 🎯 Sadece Başarılı İşlemler İçin Premium Bilgilendirme SnackBar'ı
  void _showStudioSuccessSnackBar(String mesaj) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          mesaj,
          style: GoogleFonts.inter(
            fontSize: 13,
            color: Colors.white,
            fontWeight: FontWeight.w400,
          ),
        ),
        backgroundColor: const Color(0xFF0C2411),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: Colors.green, width: 0.5),
        ),
      ),
    );
  }

  Future<void> _login() async {
    FocusScope.of(context).unfocus();
    setState(() {
      _loading = true;
      _errorMessage = null;
      _showResendButton = false;
    });

    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();

    if (email.isEmpty || password.isEmpty) {
      setState(() {
        _errorMessage = 'Lütfen e-posta ve şifre alanlarını doldurun.';
        _loading = false;
      });
      return; // SnackBar tetiklenmesi kaldırıldı, sadece panelde görünecek.
    }

    try {
      await Supabase.instance.client.auth.signInWithPassword(
        email: email,
        password: password,
      );
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const HomeScreen()),
        );
      }
    } on AuthException catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        if (e.message.contains('Email not confirmed')) {
          _errorMessage = 'E-posta adresiniz henüz onaylanmamış. Gelen kutunuzu kontrol edin veya aşağıdaki butondan tekrar isteyin.';
          _showResendButton = true;
        } else if (e.message.contains('Invalid login credentials')) {
          _errorMessage = 'E-posta adresi veya şifre hatalı.';
        } else if (e.message.contains('Network')) {
          _errorMessage = 'Bağlantı hatası. İnternetinizi kontrol edin.';
        } else {
          _errorMessage = 'Giriş hatası: ${e.message}';
        }
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _errorMessage = 'Beklenmedik bir hata oluştu.';
      });
    }
  }

  Future<void> _resendConfirmationEmail() async {
    final email = _emailController.text.trim();
    if (email.isEmpty) return;

    try {
      await Supabase.instance.client.auth.resend(
        type: OtpType.signup,
        email: email,
      );
      if (mounted) {
        setState(() {
          _errorMessage = null; // Panel temizlenir
          _showResendButton = false;
        });
        _showStudioSuccessSnackBar('Onay e-postası başarıyla tekrar gönderildi!');
      }
    } on AuthException catch (e) {
      if (!mounted) return;
      setState(() {
        if (e.message.contains('rate limit exceeded')) {
          _errorMessage = 'Çok sık e-posta talebinde bulundunuz. Lütfen biraz bekleyip tekrar deneyin.';
        } else {
          _errorMessage = 'E-posta gönderilirken bir hata oluştu: ${e.message}';
        }
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'E-posta gönderilirken beklenmedik bir hata oluştu.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        backgroundColor: const Color(0xFF000000), 
        resizeToAvoidBottomInset: true, 
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              physics: const ClampingScrollPhysics(),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 36, vertical: 24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center, 
                  children: [
                    const SizedBox(height: 20),
                    
                    // 🖤 LOGO ALANI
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
                          child: Padding(
                            padding: const EdgeInsets.only(left: 5),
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
                        ),
                      ],
                    ),
                    
                    const SizedBox(height: 54),
                    
                    // ✉️ Oval E-posta Giriş Alanı
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      decoration: BoxDecoration(
                        color: const Color(0xFF0D0D0D), 
                        borderRadius: BorderRadius.circular(30), 
                        border: Border.all(
                          color: _emailFocusNode.hasFocus 
                              ? Colors.white 
                              : Colors.white.withValues(alpha: 0.08),
                          width: 1,
                        ),
                        boxShadow: _emailFocusNode.hasFocus ? [
                          BoxShadow(
                            color: Colors.white.withValues(alpha: 0.05), 
                            blurRadius: 15,
                            spreadRadius: 1,
                          )
                        ] : [],
                      ),
                      child: TextField(
                        controller: _emailController,
                        focusNode: _emailFocusNode,
                        textAlign: TextAlign.center, 
                        style: GoogleFonts.inter(
                          color: Colors.white, 
                          fontSize: 14, 
                          letterSpacing: 1,
                          fontWeight: FontWeight.w300,
                        ),
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        decoration: InputDecoration(
                          contentPadding: const EdgeInsets.symmetric(vertical: 18, horizontal: 16),
                          // 🌟 Tıklanınca veya yazı yazılınca yazıyı tamamen sıfırlayan kusursuz mantık
                          hintText: (_emailFocusNode.hasFocus || _emailController.text.isNotEmpty) ? '' : 'E-POSTA ADRESİ',
                          hintStyle: GoogleFonts.cinzel(
                            color: Colors.grey.shade400, 
                            fontSize: 10, 
                            letterSpacing: 3,
                            fontWeight: FontWeight.w500
                          ),
                          border: InputBorder.none,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    
                    // 🔒 Oval Şifre Giriş Alanı
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      decoration: BoxDecoration(
                        color: const Color(0xFF0D0D0D),
                        borderRadius: BorderRadius.circular(30), 
                        border: Border.all(
                          color: _passwordFocusNode.hasFocus 
                              ? Colors.white 
                              : Colors.white.withValues(alpha: 0.08),
                          width: 1,
                        ),
                        boxShadow: _passwordFocusNode.hasFocus ? [
                          BoxShadow(
                            color: Colors.white.withValues(alpha: 0.05), 
                            blurRadius: 15,
                            spreadRadius: 1,
                          )
                        ] : [],
                      ),
                      child: TextField(
                        controller: _passwordController,
                        focusNode: _passwordFocusNode,
                        textAlign: TextAlign.center,
                        style: GoogleFonts.inter(
                          color: Colors.white, 
                          fontSize: 14,
                          letterSpacing: 2, 
                          fontWeight: FontWeight.w300,
                        ),
                        obscureText: _obscurePassword,
                        textInputAction: TextInputAction.done,
                        onSubmitted: (_) => _loading ? null : _login(),
                        decoration: InputDecoration(
                          contentPadding: const EdgeInsets.symmetric(vertical: 18, horizontal: 16),
                          // 🌟 Tıklanınca veya yazı yazılınca yazıyı tamamen sıfırlayan kusursuz mantık
                          hintText: (_passwordFocusNode.hasFocus || _passwordController.text.isNotEmpty) ? '' : 'ŞİFRE',
                          hintStyle: GoogleFonts.cinzel(
                            color: Colors.grey.shade400, 
                            fontSize: 10, 
                            letterSpacing: 3,
                            fontWeight: FontWeight.w500
                          ),
                          border: InputBorder.none,
                          // Göz ikonu ortalamayı bozmasın diye prefix boş bir alanla dengelendi
                          prefixIcon: const Padding(
                            padding: EdgeInsets.only(left: 16),
                            child: SizedBox(width: 18),
                          ),
                          suffixIcon: Padding(
                            padding: const EdgeInsets.only(right: 16), 
                            child: IconButton(
                              icon: Icon(
                                _obscurePassword ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                                color: Colors.grey.shade700,
                                size: 18,
                              ),
                              onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                            ),
                          ),
                        ),
                      ),
                    ),
                    
                    const SizedBox(height: 32),
                    
                    // 🔳 Oval Giriş Butonu
                    SizedBox(
                      width: double.infinity,
                      height: 54,
                      child: ElevatedButton(
                        onPressed: _loading ? null : _login,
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
                                  'STUDIOYA GİRİŞ YAP',
                                  style: GoogleFonts.cinzel(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    letterSpacing: 4,
                                  ),
                                ),
                              ),
                      ),
                    ),
                    
                    // 🎯 TEKİL HATA PANELİ (Görseldeki ikileme tamamen çözüldü)
                    if (_errorMessage != null) ...[
                      const SizedBox(height: 24),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: const Color(0xFF0A0202), 
                          border: Border.all(color: Colors.red.withValues(alpha: 0.15), width: 1), 
                          borderRadius: BorderRadius.circular(16), 
                        ),
                        child: Column(
                          children: [
                            Text(
                              _errorMessage!,
                              textAlign: TextAlign.center,
                              style: GoogleFonts.inter(
                                color: const Color(0xFFFFDCDC),
                                fontSize: 12,
                                height: 1.5,
                                fontWeight: FontWeight.w300,
                              ),
                            ),
                            if (_showResendButton) ...[
                              const SizedBox(height: 16),
                              SizedBox(
                                width: double.infinity,
                                height: 42,
                                child: TextButton(
                                  onPressed: _resendConfirmationEmail,
                                  style: TextButton.styleFrom(
                                    backgroundColor: Colors.white,
                                    foregroundColor: Colors.black,
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
                                  ),
                                  child: Text(
                                    'Onay Linkini Tekrar Gönder',
                                    style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.w600),
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],

                    const SizedBox(height: 48),
                    
                    // Alt Yönlendirme Linki
                    TextButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const RegisterScreen()),
                        );
                      },
                      child: RichText(
                        text: TextSpan(
                          style: GoogleFonts.inter(fontSize: 12, color: Colors.grey.shade500, letterSpacing: 0.5),
                          children: const [
                            TextSpan(text: 'Black Two üyesi değil misiniz? '),
                            TextSpan(
                              text: 'Kayıt Olun',
                              style: TextStyle(
                                color: Colors.white, 
                                fontWeight: FontWeight.w600,
                                decoration: TextDecoration.underline,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}