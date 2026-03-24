import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isPasswordVisible = false;
  bool _isLoading = false;

  late AnimationController _animController;
  late Animation<double> _fadeAnim;
  late Animation<Offset> _slideAnim;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _fadeAnim = CurvedAnimation(parent: _animController, curve: Curves.easeOut);
    _slideAnim = Tween<Offset>(
      begin: const Offset(0, 0.08),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _animController, curve: Curves.easeOut));
    _animController.forward();
  }

  @override
  void dispose() {
    _animController.dispose();
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final success = await authProvider.login(
      _usernameController.text.trim(),
      _passwordController.text,
    );

    setState(() => _isLoading = false);

    if (!mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Selamat datang, ${authProvider.currentUser?.fullname}!',
          ),
          backgroundColor: const Color(0xFFB8860B),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Username atau password salah'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final bgColor = isDark ? const Color(0xFF12100A) : const Color(0xFFFFFDF5);
    final cardColor = isDark ? const Color(0xFF1A1600) : Colors.white;
    final goldPrimary =
        isDark ? const Color(0xFFFFD700) : const Color(0xFFB8860B);
    final goldAccent = const Color(0xFFD4AF37);
    final borderColor =
        isDark ? const Color(0xFF4D3D00) : const Color(0xFFE8D5A3);
    final subtitleColor =
        isDark ? const Color(0xFFCFBF80) : const Color(0xFF9E7D00);

    return Scaffold(
      backgroundColor: bgColor,
      body: Stack(
        children: [
          // ── Decorative background circles ──────────────────────────────
          Positioned(
            top: -80,
            right: -60,
            child: _GoldCircle(
              size: 260,
              color: goldPrimary.withOpacity(isDark ? 0.07 : 0.09),
            ),
          ),
          Positioned(
            bottom: -100,
            left: -80,
            child: _GoldCircle(
              size: 300,
              color: goldAccent.withOpacity(isDark ? 0.06 : 0.08),
            ),
          ),
          Positioned(
            top: 180,
            left: -40,
            child: _GoldCircle(
              size: 120,
              color: goldPrimary.withOpacity(isDark ? 0.05 : 0.06),
            ),
          ),

          // ── Main content ───────────────────────────────────────────────
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                    horizontal: 28.0, vertical: 32.0),
                child: FadeTransition(
                  opacity: _fadeAnim,
                  child: SlideTransition(
                    position: _slideAnim,
                    child: Form(
                      key: _formKey,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // ── Logo & Brand ─────────────────────────────
                          Center(
                            child: Container(
                              width: 88,
                              height: 88,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: RadialGradient(
                                  colors: [
                                    goldAccent.withOpacity(0.18),
                                    goldPrimary.withOpacity(0.06),
                                  ],
                                ),
                                border: Border.all(
                                  color: goldAccent.withOpacity(0.5),
                                  width: 1.5,
                                ),
                              ),
                              child: Center(
                                child: _CarLogoWidget(
                                  color: goldPrimary,
                                  size: 52,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 20),

                          // Brand name
                          Text(
                            'GoldenWheel',
                            style: TextStyle(
                              fontSize: 30,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1.2,
                              color: goldPrimary,
                              height: 1.1,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 6),

                          // Gold divider accent
                          Center(
                            child: Container(
                              width: 48,
                              height: 2,
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    Colors.transparent,
                                    goldAccent,
                                    Colors.transparent,
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(2),
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),

                          Text(
                            'Manajemen Inventory & Penjualan Otomotif',
                            style: TextStyle(
                              fontSize: 13,
                              color: subtitleColor,
                              letterSpacing: 0.3,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 40),

                          // ── Login Card ───────────────────────────────
                          Container(
                            padding: const EdgeInsets.all(28),
                            decoration: BoxDecoration(
                              color: cardColor,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: borderColor,
                                width: 1,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: goldPrimary
                                      .withOpacity(isDark ? 0.08 : 0.06),
                                  blurRadius: 32,
                                  offset: const Offset(0, 8),
                                ),
                              ],
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Text(
                                  'Masuk ke Akun',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w700,
                                    color: isDark
                                        ? const Color(0xFFFFF8DC)
                                        : const Color(0xFF3A2D00),
                                    letterSpacing: 0.2,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Silakan login untuk melanjutkan',
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    color: subtitleColor,
                                  ),
                                ),
                                const SizedBox(height: 24),

                                // Username field
                                _GoldTextField(
                                  controller: _usernameController,
                                  label: 'Username',
                                  hint: 'Masukkan username',
                                  icon: Icons.person_outline_rounded,
                                  goldColor: goldPrimary,
                                  borderColor: borderColor,
                                  fillColor: isDark
                                      ? const Color(0xFF12100A)
                                      : const Color(0xFFFFFDF5),
                                  textColor: isDark
                                      ? const Color(0xFFFFF8DC)
                                      : const Color(0xFF1C1B00),
                                  labelColor: subtitleColor,
                                  textInputAction: TextInputAction.next,
                                  validator: (value) {
                                    if (value == null || value.isEmpty) {
                                      return 'Username tidak boleh kosong';
                                    }
                                    return null;
                                  },
                                ),
                                const SizedBox(height: 16),

                                // Password field
                                _GoldTextField(
                                  controller: _passwordController,
                                  label: 'Password',
                                  hint: 'Masukkan password',
                                  icon: Icons.lock_outline_rounded,
                                  goldColor: goldPrimary,
                                  borderColor: borderColor,
                                  fillColor: isDark
                                      ? const Color(0xFF12100A)
                                      : const Color(0xFFFFFDF5),
                                  textColor: isDark
                                      ? const Color(0xFFFFF8DC)
                                      : const Color(0xFF1C1B00),
                                  labelColor: subtitleColor,
                                  obscureText: !_isPasswordVisible,
                                  textInputAction: TextInputAction.done,
                                  onFieldSubmitted: (_) => _handleLogin(),
                                  suffixIcon: IconButton(
                                    icon: Icon(
                                      _isPasswordVisible
                                          ? Icons.visibility_off_outlined
                                          : Icons.visibility_outlined,
                                      color: goldPrimary.withOpacity(0.7),
                                      size: 20,
                                    ),
                                    onPressed: () => setState(() {
                                      _isPasswordVisible = !_isPasswordVisible;
                                    }),
                                  ),
                                  validator: (value) {
                                    if (value == null || value.isEmpty) {
                                      return 'Password tidak boleh kosong';
                                    }
                                    return null;
                                  },
                                ),
                                const SizedBox(height: 28),

                                // Login button
                                SizedBox(
                                  height: 52,
                                  child: DecoratedBox(
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        colors: _isLoading
                                            ? [
                                                goldPrimary.withOpacity(0.5),
                                                goldAccent.withOpacity(0.5),
                                              ]
                                            : [
                                                goldPrimary,
                                                goldAccent,
                                                goldPrimary,
                                              ],
                                        stops: _isLoading
                                            ? null
                                            : const [0.0, 0.5, 1.0],
                                        begin: Alignment.centerLeft,
                                        end: Alignment.centerRight,
                                      ),
                                      borderRadius: BorderRadius.circular(12),
                                      boxShadow: _isLoading
                                          ? []
                                          : [
                                              BoxShadow(
                                                color: goldPrimary
                                                    .withOpacity(0.35),
                                                blurRadius: 16,
                                                offset: const Offset(0, 4),
                                              ),
                                            ],
                                    ),
                                    child: ElevatedButton(
                                      onPressed:
                                          _isLoading ? null : _handleLogin,
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Colors.transparent,
                                        shadowColor: Colors.transparent,
                                        foregroundColor: isDark
                                            ? const Color(0xFF3A2D00)
                                            : Colors.white,
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(12),
                                        ),
                                        elevation: 0,
                                      ),
                                      child: _isLoading
                                          ? SizedBox(
                                              height: 22,
                                              width: 22,
                                              child: CircularProgressIndicator(
                                                strokeWidth: 2.5,
                                                valueColor:
                                                    AlwaysStoppedAnimation<
                                                        Color>(
                                                  isDark
                                                      ? const Color(0xFF3A2D00)
                                                      : Colors.white,
                                                ),
                                              ),
                                            )
                                          : Text(
                                              'Masuk',
                                              style: TextStyle(
                                                fontSize: 16,
                                                fontWeight: FontWeight.w700,
                                                letterSpacing: 0.8,
                                                color: isDark
                                                    ? const Color(0xFF3A2D00)
                                                    : Colors.white,
                                              ),
                                            ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 32),

                          // Footer
                          Text(
                            '© 2024 GoldenWheel. Hak cipta dilindungi.',
                            style: TextStyle(
                              fontSize: 11,
                              color: subtitleColor.withOpacity(0.6),
                              letterSpacing: 0.2,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Helper Widgets ──────────────────────────────────────────────────────────

class _GoldCircle extends StatelessWidget {
  final double size;
  final Color color;

  const _GoldCircle({required this.size, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color,
      ),
    );
  }
}

class _GoldTextField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final String hint;
  final IconData icon;
  final Color goldColor;
  final Color borderColor;
  final Color fillColor;
  final Color textColor;
  final Color labelColor;
  final bool obscureText;
  final TextInputAction textInputAction;
  final ValueChanged<String>? onFieldSubmitted;
  final Widget? suffixIcon;
  final String? Function(String?)? validator;

  const _GoldTextField({
    required this.controller,
    required this.label,
    required this.hint,
    required this.icon,
    required this.goldColor,
    required this.borderColor,
    required this.fillColor,
    required this.textColor,
    required this.labelColor,
    this.obscureText = false,
    this.textInputAction = TextInputAction.next,
    this.onFieldSubmitted,
    this.suffixIcon,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      obscureText: obscureText,
      textInputAction: textInputAction,
      onFieldSubmitted: onFieldSubmitted,
      validator: validator,
      style: TextStyle(color: textColor, fontSize: 14.5),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        labelStyle: TextStyle(color: labelColor, fontSize: 13),
        hintStyle: TextStyle(color: labelColor.withOpacity(0.5), fontSize: 13),
        filled: true,
        fillColor: fillColor,
        prefixIcon: Icon(icon, color: goldColor.withOpacity(0.75), size: 20),
        suffixIcon: suffixIcon,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: borderColor),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: borderColor),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: goldColor, width: 1.8),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Colors.red),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Colors.red, width: 1.8),
        ),
      ),
    );
  }
}

// ─── Custom Car Logo Widget ──────────────────────────────────────────────────

class _CarLogoWidget extends StatelessWidget {
  final Color color;
  final double size;

  const _CarLogoWidget({required this.color, required this.size});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(size, size * 0.65),
      painter: _CarLogoPainter(color: color),
    );
  }
}

class _CarLogoPainter extends CustomPainter {
  final Color color;

  _CarLogoPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final strokePaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.045
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final w = size.width;
    final h = size.height;

    // Body bawah
    final bodyPath = Path();
    bodyPath.moveTo(w * 0.06, h * 0.72);
    bodyPath.lineTo(w * 0.06, h * 0.60);
    bodyPath.lineTo(w * 0.12, h * 0.60);
    bodyPath.arcToPoint(Offset(w * 0.30, h * 0.60),
        radius: Radius.circular(w * 0.09), clockwise: false);
    bodyPath.lineTo(w * 0.68, h * 0.60);
    bodyPath.arcToPoint(Offset(w * 0.88, h * 0.60),
        radius: Radius.circular(w * 0.09), clockwise: false);
    bodyPath.lineTo(w * 0.94, h * 0.60);
    bodyPath.lineTo(w * 0.94, h * 0.72);
    bodyPath.close();
    canvas.drawPath(bodyPath, paint);

    // Cabin
    final cabinPath = Path();
    cabinPath.moveTo(w * 0.10, h * 0.61);
    cabinPath.lineTo(w * 0.24, h * 0.30);
    cabinPath.quadraticBezierTo(w * 0.30, h * 0.18, w * 0.42, h * 0.16);
    cabinPath.lineTo(w * 0.60, h * 0.16);
    cabinPath.quadraticBezierTo(w * 0.72, h * 0.17, w * 0.78, h * 0.28);
    cabinPath.lineTo(w * 0.90, h * 0.61);
    cabinPath.close();
    canvas.drawPath(cabinPath, paint);

    // Kaca (transparan)
    final glassPaint = Paint()
      ..color = color.withOpacity(0.22)
      ..style = PaintingStyle.fill;

    final frontGlass = Path();
    frontGlass.moveTo(w * 0.58, h * 0.21);
    frontGlass.lineTo(w * 0.63, h * 0.21);
    frontGlass.quadraticBezierTo(w * 0.71, h * 0.22, w * 0.76, h * 0.32);
    frontGlass.lineTo(w * 0.86, h * 0.57);
    frontGlass.lineTo(w * 0.62, h * 0.57);
    frontGlass.close();
    canvas.drawPath(frontGlass, glassPaint);

    final rearGlass = Path();
    rearGlass.moveTo(w * 0.17, h * 0.57);
    rearGlass.lineTo(w * 0.28, h * 0.34);
    rearGlass.quadraticBezierTo(w * 0.33, h * 0.22, w * 0.42, h * 0.21);
    rearGlass.lineTo(w * 0.56, h * 0.21);
    rearGlass.lineTo(w * 0.56, h * 0.57);
    rearGlass.close();
    canvas.drawPath(rearGlass, glassPaint);

    canvas.drawPath(cabinPath, strokePaint..style = PaintingStyle.stroke);

    // Roda kiri
    canvas.drawCircle(Offset(w * 0.21, h * 0.74), w * 0.115, paint);
    canvas.drawCircle(
        Offset(w * 0.21, h * 0.74),
        w * 0.065,
        Paint()
          ..color = color.withOpacity(0.25)
          ..style = PaintingStyle.fill);
    canvas.drawCircle(
        Offset(w * 0.21, h * 0.74),
        w * 0.065,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = size.width * 0.03);

    // Roda kanan
    canvas.drawCircle(Offset(w * 0.79, h * 0.74), w * 0.115, paint);
    canvas.drawCircle(
        Offset(w * 0.79, h * 0.74),
        w * 0.065,
        Paint()
          ..color = color.withOpacity(0.25)
          ..style = PaintingStyle.fill);
    canvas.drawCircle(
        Offset(w * 0.79, h * 0.74),
        w * 0.065,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = size.width * 0.03);

    // Lampu depan
    canvas.drawRRect(
        RRect.fromRectAndRadius(
            Rect.fromLTWH(w * 0.855, h * 0.46, w * 0.07, h * 0.10),
            const Radius.circular(3)),
        Paint()
          ..color = color.withOpacity(0.5)
          ..style = PaintingStyle.fill);

    // Lampu belakang
    canvas.drawRRect(
        RRect.fromRectAndRadius(
            Rect.fromLTWH(w * 0.075, h * 0.46, w * 0.06, h * 0.10),
            const Radius.circular(3)),
        Paint()
          ..color = color.withOpacity(0.5)
          ..style = PaintingStyle.fill);
  }

  @override
  bool shouldRepaint(covariant _CarLogoPainter oldDelegate) =>
      oldDelegate.color != color;
}
