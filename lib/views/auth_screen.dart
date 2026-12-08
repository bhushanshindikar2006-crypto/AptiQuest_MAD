import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/user_provider.dart';
import '../utils/colors.dart';
import 'dart:math' as math;

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> with TickerProviderStateMixin {
  bool _isLogin = true;
  bool _isLoading = false;
  bool _obscurePassword = true;
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _nameController = TextEditingController();

  late AnimationController _bgController;
  late AnimationController _cardController;
  late AnimationController _pulseController;
  late Animation<double> _cardSlide;
  late Animation<double> _cardFade;
  late Animation<double> _pulse;

  @override
  void initState() {
    super.initState();
    _bgController = AnimationController(vsync: this, duration: const Duration(seconds: 8))..repeat();
    _pulseController = AnimationController(vsync: this, duration: const Duration(seconds: 2))..repeat(reverse: true);
    _pulse = Tween<double>(begin: 0.95, end: 1.05).animate(CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut));
    _cardController = AnimationController(vsync: this, duration: const Duration(milliseconds: 700));
    _cardSlide = Tween<double>(begin: 60, end: 0).animate(CurvedAnimation(parent: _cardController, curve: Curves.easeOutCubic));
    _cardFade = Tween<double>(begin: 0, end: 1).animate(CurvedAnimation(parent: _cardController, curve: Curves.easeOut));
    _cardController.forward();
  }

  @override
  void dispose() {
    _bgController.dispose();
    _cardController.dispose();
    _pulseController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  void _toggleAuthMode() {
    setState(() => _isLogin = !_isLogin);
    Provider.of<UserProvider>(context, listen: false).clearError();
    _cardController.reset();
    _cardController.forward();
  }

  Future<void> _forgotPassword() async {
    final email = _emailController.text.trim();
    if (email.isEmpty || !email.contains('@')) {
      _showSnack('Enter a valid email first to reset password', AppColors.accentOrange);
      return;
    }
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    final sent = await userProvider.sendPasswordResetEmail(email);
    if (!mounted) return;
    if (sent) {
      _showSnack('Password reset link sent to $email', AppColors.successGreen);
    } else {
      _showSnack(userProvider.errorMessage ?? 'Failed to send reset link', AppColors.errorRed);
    }
  }

  Future<void> _signInWithGoogle() async {
    setState(() => _isLoading = true);
    try {
      final userProvider = Provider.of<UserProvider>(context, listen: false);
      final success = await userProvider.signInWithGoogle();
      if (success && mounted) {
        // MODIFIED: route by role
        final route = userProvider.isFaculty ? '/faculty_dashboard' : '/dashboard';
        Navigator.pushReplacementNamed(context, route);
      }
    } catch (e) {
      if (mounted) _showSnack('Google sign-in failed: $e', AppColors.errorRed);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);
    try {
      final userProvider = Provider.of<UserProvider>(context, listen: false);
      bool success;
      if (_isLogin) {
        success = await userProvider.signInWithEmail(_emailController.text.trim(), _passwordController.text);
      } else {
        success = await userProvider.registerWithEmail(_emailController.text.trim(), _passwordController.text, _nameController.text.trim());
      }
      if (success && mounted) {
        // MODIFIED: route by role
        final route = userProvider.isFaculty ? '/faculty_dashboard' : '/dashboard';
        Navigator.pushReplacementNamed(context, route);
      }
    } catch (e) {
      if (mounted) _showSnack('Error: $e', AppColors.errorRed);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showSnack(String msg, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg),
      backgroundColor: color,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return Scaffold(
      body: Stack(
        children: [
          // Animated background
          AnimatedBuilder(
            animation: _bgController,
            builder: (context, child) => Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment(math.sin(_bgController.value * math.pi * 2) * 0.5, -1),
                  end: Alignment(math.cos(_bgController.value * math.pi * 2) * 0.5, 1),
                  colors: const [Color(0xFF0F172A), Color(0xFF1E3A8A), Color(0xFF0F172A)],
                ),
              ),
            ),
          ),
          // Floating orbs
          _floatingOrb(size: 250, color: const Color(0xFF3B82F6).withOpacity(0.12), cx: 0.1, cy: 0.1, speed: 1.0),
          _floatingOrb(size: 200, color: const Color(0xFF8B5CF6).withOpacity(0.10), cx: 0.85, cy: 0.25, speed: 0.7),
          _floatingOrb(size: 180, color: const Color(0xFF06B6D4).withOpacity(0.08), cx: 0.5, cy: 0.85, speed: 1.3),
          // Grid
          CustomPaint(size: size, painter: _GridPainter()),
          // Content
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                children: [
                  const SizedBox(height: 40),
                  // Logo
                  AnimatedBuilder(
                    animation: _pulse,
                    builder: (context, child) => Transform.scale(scale: _pulse.value, child: child),
                    child: Container(
                      width: 90, height: 90,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: const LinearGradient(colors: [Color(0xFF3B82F6), Color(0xFF8B5CF6)]),
                        boxShadow: [BoxShadow(color: const Color(0xFF3B82F6).withOpacity(0.5), blurRadius: 30, spreadRadius: 5)],
                      ),
                      child: const Center(child: Text('AQ', style: TextStyle(fontSize: 34, fontWeight: FontWeight.w900, color: Colors.white, letterSpacing: 1))),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Colors.white.withOpacity(0.2)),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('⚡', style: TextStyle(fontSize: 14)),
                        SizedBox(width: 6),
                        Text('Level up your aptitude', style: TextStyle(color: Colors.white70, fontSize: 13, letterSpacing: 0.5)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 32),
                  // Card
                  AnimatedBuilder(
                    animation: _cardController,
                    builder: (context, child) => Transform.translate(
                      offset: Offset(0, _cardSlide.value),
                      child: Opacity(opacity: _cardFade.value, child: child),
                    ),
                    child: Container(
                      decoration: BoxDecoration(
                        color: const Color(0xFF1E293B),
                        borderRadius: BorderRadius.circular(28),
                        border: Border.all(color: Colors.white.withOpacity(0.08), width: 1.5),
                        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.4), blurRadius: 40, offset: const Offset(0, 20))],
                      ),
                      padding: const EdgeInsets.all(28),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Tabs
                          Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(color: Colors.white.withOpacity(0.06), borderRadius: BorderRadius.circular(14)),
                            child: Row(children: [_buildTab('Sign In', _isLogin), _buildTab('Sign Up', !_isLogin)]),
                          ),
                          const SizedBox(height: 28),
                          Text(_isLogin ? 'Welcome back, hero! 🏆' : 'Start your quest! 🚀',
                              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: Colors.white, letterSpacing: -0.3)),
                          const SizedBox(height: 6),
                          Text(_isLogin ? 'Continue where you left off' : 'Join thousands of top performers',
                              style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 14)),
                          const SizedBox(height: 24),
                          // Error
                          Consumer<UserProvider>(builder: (context, up, child) {
                            if (up.errorMessage != null) {
                              return Container(
                                margin: const EdgeInsets.only(bottom: 16),
                                padding: const EdgeInsets.all(14),
                                decoration: BoxDecoration(
                                  color: AppColors.errorRed.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: AppColors.errorRed.withOpacity(0.4)),
                                ),
                                child: Row(children: [
                                  const Icon(Icons.error_outline, color: AppColors.errorRed, size: 18),
                                  const SizedBox(width: 10),
                                  Expanded(child: Text(up.errorMessage!, style: const TextStyle(color: AppColors.errorRed, fontSize: 13))),
                                  GestureDetector(onTap: () => up.clearError(), child: const Icon(Icons.close, color: AppColors.errorRed, size: 16)),
                                ]),
                              );
                            }
                            return const SizedBox.shrink();
                          }),
                          // Form
                          Form(
                            key: _formKey,
                            child: Column(children: [
                              if (!_isLogin) ...[
                                _buildTextField(controller: _nameController, hint: 'Full Name', icon: Icons.person_outline_rounded,
                                    validator: (v) => v == null || v.isEmpty ? 'Please enter your name' : null),
                                const SizedBox(height: 14),
                              ],
                              _buildTextField(
                                controller: _emailController, hint: 'Email Address', icon: Icons.email_outlined,
                                keyboardType: TextInputType.emailAddress,
                                validator: (v) {
                                  if (v == null || v.isEmpty) return 'Please enter your email';
                                  if (!v.contains('@') || !v.contains('.')) return 'Enter a valid email';
                                  return null;
                                },
                              ),
                              const SizedBox(height: 14),
                              _buildTextField(
                                controller: _passwordController, hint: 'Password', icon: Icons.lock_outline_rounded,
                                obscureText: _obscurePassword,
                                suffixIcon: GestureDetector(
                                  onTap: () => setState(() => _obscurePassword = !_obscurePassword),
                                  child: Icon(_obscurePassword ? Icons.visibility_off_outlined : Icons.visibility_outlined, color: Colors.white38, size: 20),
                                ),
                                validator: (v) {
                                  if (v == null || v.isEmpty) return 'Please enter your password';
                                  if (!_isLogin && v.length < 6) return 'Minimum 6 characters';
                                  return null;
                                },
                              ),
                            ]),
                          ),
                          if (_isLogin) ...[
                            const SizedBox(height: 8),
                            Align(
                              alignment: Alignment.centerRight,
                              child: GestureDetector(
                                onTap: _forgotPassword,
                                child: const Text('Forgot Password?', style: TextStyle(color: Color(0xFF60A5FA), fontSize: 13, fontWeight: FontWeight.w500)),
                              ),
                            ),
                          ],
                          const SizedBox(height: 24),
                          // Submit
                          GestureDetector(
                            onTap: _isLoading ? null : _submitForm,
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              height: 54,
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(colors: [Color(0xFF3B82F6), Color(0xFF8B5CF6)]),
                                borderRadius: BorderRadius.circular(14),
                                boxShadow: _isLoading ? [] : [BoxShadow(color: const Color(0xFF3B82F6).withOpacity(0.4), blurRadius: 20, offset: const Offset(0, 8))],
                              ),
                              child: Center(
                                child: _isLoading
                                    ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.5, valueColor: AlwaysStoppedAnimation<Color>(Colors.white)))
                                    : Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                                        Text(_isLogin ? 'Enter the Arena' : 'Begin Quest',
                                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 16, letterSpacing: 0.3)),
                                        const SizedBox(width: 8),
                                        const Icon(Icons.arrow_forward_rounded, color: Colors.white, size: 18),
                                      ]),
                              ),
                            ),
                          ),
                          const SizedBox(height: 20),
                          Row(children: [
                            Expanded(child: Divider(color: Colors.white.withOpacity(0.1))),
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 14),
                              child: Text('OR', style: TextStyle(color: Colors.white.withOpacity(0.3), fontSize: 12, fontWeight: FontWeight.w600)),
                            ),
                            Expanded(child: Divider(color: Colors.white.withOpacity(0.1))),
                          ]),
                          const SizedBox(height: 20),
                          // Google
                          GestureDetector(
                            onTap: _isLoading ? null : _signInWithGoogle,
                            child: Container(
                              height: 50,
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.06),
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(color: Colors.white.withOpacity(0.1)),
                              ),
                              child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                                Container(
                                  width: 24, height: 24,
                                  decoration: const BoxDecoration(shape: BoxShape.circle, color: Colors.white),
                                  child: const Center(child: Text('G', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: Color(0xFF4285F4)))),
                                ),
                                const SizedBox(width: 12),
                                const Text('Continue with Google', style: TextStyle(color: Colors.white70, fontSize: 15, fontWeight: FontWeight.w500)),
                              ]),
                            ),
                          ),
                          const SizedBox(height: 20),
                          Center(
                            child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                              Text(_isLogin ? "New to AptiQuest? " : "Already have an account? ",
                                  style: TextStyle(color: Colors.white.withOpacity(0.4), fontSize: 14)),
                              GestureDetector(
                                onTap: _isLoading ? null : _toggleAuthMode,
                                child: Text(_isLogin ? 'Join now' : 'Sign In',
                                    style: const TextStyle(color: Color(0xFF60A5FA), fontWeight: FontWeight.w700, fontSize: 14)),
                              ),
                            ]),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 30),
                  // Bottom stats
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _statBadge('50K+', 'Students'),
                      _statBadge('1M+', 'Questions'),
                      _statBadge('4.9★', 'Rating'),
                    ],
                  ),
                  const SizedBox(height: 30),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTab(String label, bool active) {
    return Expanded(
      child: GestureDetector(
        onTap: () { if ((label == 'Sign In') != _isLogin) _toggleAuthMode(); },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: active ? const Color(0xFF3B82F6) : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
            boxShadow: active ? [BoxShadow(color: const Color(0xFF3B82F6).withOpacity(0.4), blurRadius: 12, offset: const Offset(0, 4))] : [],
          ),
          child: Center(child: Text(label, style: TextStyle(color: active ? Colors.white : Colors.white38, fontWeight: FontWeight.w600, fontSize: 14))),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    TextInputType? keyboardType,
    bool obscureText = false,
    Widget? suffixIcon,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      obscureText: obscureText,
      style: const TextStyle(color: Colors.white, fontSize: 15),
      validator: validator,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: Colors.white.withOpacity(0.3), fontSize: 14),
        prefixIcon: Icon(icon, color: Colors.white38, size: 20),
        suffixIcon: suffixIcon,
        filled: true,
        fillColor: Colors.white.withOpacity(0.06),
        errorStyle: const TextStyle(color: Color(0xFFFC8181), fontSize: 12),
        contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: Colors.white.withOpacity(0.08))),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: Colors.white.withOpacity(0.08))),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: Color(0xFF3B82F6), width: 1.5)),
        errorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: Color(0xFFFC8181), width: 1.2)),
        focusedErrorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: Color(0xFFFC8181), width: 1.5)),
      ),
    );
  }

  Widget _statBadge(String value, String label) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(children: [
        Text(value, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 18)),
        Text(label, style: TextStyle(color: Colors.white.withOpacity(0.4), fontSize: 12)),
      ]),
    );
  }

  Widget _floatingOrb({required double size, required Color color, required double cx, required double cy, required double speed}) {
    return AnimatedBuilder(
      animation: _bgController,
      builder: (context, child) {
        final s = MediaQuery.of(context).size;
        final dx = math.sin(_bgController.value * math.pi * 2 * speed) * 30;
        final dy = math.cos(_bgController.value * math.pi * 2 * speed) * 20;
        return Positioned(
          left: s.width * cx - size / 2 + dx,
          top: s.height * cy - size / 2 + dy,
          child: Container(width: size, height: size, decoration: BoxDecoration(shape: BoxShape.circle, color: color)),
        );
      },
    );
  }
}

class _GridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.white.withOpacity(0.025)..strokeWidth = 0.5;
    for (double x = 0; x <= size.width; x += 40) canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    for (double y = 0; y <= size.height; y += 40) canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
  }
  @override
  bool shouldRepaint(_GridPainter old) => false;
}
