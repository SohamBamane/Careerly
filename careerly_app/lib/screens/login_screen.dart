import 'package:flutter/material.dart';
import 'dart:math' as math;
import '../services/api_service.dart';
import '../services/auth_service.dart';
import '../theme/app_theme.dart';

class LoginScreen extends StatefulWidget {
  final VoidCallback? onThemeToggle;
  final bool? isDarkMode;
  final VoidCallback? onLoginSuccess;

  const LoginScreen({super.key, this.onThemeToggle, this.isDarkMode, this.onLoginSuccess});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  bool isLoading = false;
  bool isPasswordVisible = false;
  bool isRegistering = false;
  String? error;

  // Animation controllers
  late AnimationController _floatingIconsController;
  late AnimationController _fadeInController;
  late AnimationController _pulseController;
  late AnimationController _pathController;


  // Career-related icons for floating animation
  final List<IconData> careerIcons = [
    Icons.work_outline,
    Icons.school_outlined,
    Icons.trending_up,
    Icons.lightbulb_outline,
    Icons.code,
    Icons.analytics_outlined,
    Icons.psychology_outlined,
    Icons.rocket_launch_outlined,
    Icons.star_outline,
    Icons.auto_graph,
  ];

  @override
  void initState() {
    super.initState();
    _initializeApi();
    _setupAnimations();
  }

  void _setupAnimations() {
    // Floating icons animation - slower for smooth effect
    _floatingIconsController = AnimationController(
      duration: const Duration(seconds: 30),
      vsync: this,
    )..repeat();

    // Fade in animation for form elements
    _fadeInController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );

    // Pulse animation for logo
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 2500),
      vsync: this,
    )..repeat(reverse: true);

    // Path drawing animation - slower
    _pathController = AnimationController(
      duration: const Duration(seconds: 8),
      vsync: this,
    )..repeat();

    // Start fade in animation
    _fadeInController.forward();
  }

  Future<void> _initializeApi() async {
    await ApiService.initializeBaseUrl();
  }

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    _floatingIconsController.dispose();
    _fadeInController.dispose();
    _pulseController.dispose();
    _pathController.dispose();
    super.dispose();
  }

  Future<void> handleLogin() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      isLoading = true;
      error = null;
    });

    try {
      final data = await ApiService.login(
        emailController.text.trim(),
        passwordController.text.trim(),
      );

      if (data != null && data["token"] != null) {
        await AuthService.saveToken(data["token"]);
        if (data["user"] != null) {
          await AuthService.saveUser(data["user"]);
        }

        if (mounted) {
          // Notify parent that login was successful
          widget.onLoginSuccess?.call();
        }
      } else {
        setState(() => error = "Invalid email or password");
      }
    } catch (e) {
      setState(() => error = "Connection error. Please try again.");
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  String? validateEmail(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please enter your email';
    }
    if (!value.contains('@') || !value.contains('.')) {
      return 'Please enter a valid email';
    }
    return null;
  }

  String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please enter your password';
    }
    if (value.length < 6) {
      return 'Password must be at least 6 characters';
    }
    return null;
  }

  String? validateName(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please enter your name';
    }
    if (value.length < 2) {
      return 'Name must be at least 2 characters';
    }
    return null;
  }

  Future<void> handleRegister() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      isLoading = true;
      error = null;
    });

    try {
      final data = await ApiService.register(
        nameController.text.trim(),
        emailController.text.trim(),
        passwordController.text.trim(),
      );

      if (data != null && data["token"] != null) {
        await AuthService.saveToken(data["token"]);
        if (data["user"] != null) {
          await AuthService.saveUser(data["user"]);
        }

        if (mounted) {
          // Notify parent that registration/login was successful
          widget.onLoginSuccess?.call();
        }
      } else {
        setState(() => error = "Registration failed. Please try again.");
      }
    } catch (e) {
      setState(() => error = "Connection error. Please try again.");
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryColor = Theme.of(context).primaryColor;
    // Spectral Dark palette
    const darkBg = Color(0xFF0F0B14);
    const mutedMagenta = Color(0xFFC77DFF);
    const softPeach = Color(0xFFF4A6C1);

    return Scaffold(
      body: Stack(
        children: [
          _buildAnimatedBackground(isDark),
          ..._buildFloatingIcons(primaryColor, isDark),
          _buildAnimatedPaths(primaryColor),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      // Animated Logo at the top
                      // Logo and app name with no space between
                      Padding(
                        padding: const EdgeInsets.only(top: 24.0),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            AnimatedBuilder(
                              animation: _pulseController,
                              builder: (context, child) {
                                final curve = Curves.easeInOut.transform(_pulseController.value);
                                final scale = 1.0 + 0.025 * math.sin(curve * 2 * math.pi);
                                return Transform.scale(
                                  scale: scale,
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(70),
                                    child: Image.asset(
                                      'assets/images/logo.png',
                                      height: 140,
                                    ),
                                  ),
                                );
                              },
                            ),
                            Image.asset(
                              'assets/images/careerly_name.png',
                              height: 110,
                              fit: BoxFit.contain,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        "Your Career, Your Path",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w500,
                          color: isDark ? softPeach : AppTheme.primary,
                          letterSpacing: 1.0,
                        ),
                      ),
                      const SizedBox(height: 40),
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: isDark ? darkBg.withValues(alpha: 0.85) : Colors.white,
                          borderRadius: BorderRadius.circular(32),
                          boxShadow: [
                            BoxShadow(
                              color: isDark ? mutedMagenta.withValues(alpha: 0.10) : Colors.black.withValues(alpha: 0.08),
                              blurRadius: 32,
                              offset: const Offset(0, 12),
                            ),
                          ],
                          border: isDark ? Border.all(color: mutedMagenta.withValues(alpha: 0.18), width: 1.2) : null,
                        ),
                        child: Column(
                          children: [
                            AnimatedSize(
                              duration: const Duration(milliseconds: 300),
                              curve: Curves.easeInOut,
                              child: isRegistering
                                  ? Column(
                                      children: [
                                        _buildAnimatedTextField(
                                          controller: nameController,
                                          label: "Full Name",
                                          hint: "Enter your full name",
                                          icon: Icons.person_outlined,
                                          validator: validateName,
                                        ),
                                        const SizedBox(height: 16),
                                      ],
                                    )
                                  : const SizedBox.shrink(),
                            ),
                            _buildAnimatedTextField(
                              controller: emailController,
                              label: "Email",
                              hint: "Enter your email",
                              icon: Icons.email_outlined,
                              keyboardType: TextInputType.emailAddress,
                              validator: validateEmail,
                            ),
                            const SizedBox(height: 16),
                            _buildAnimatedTextField(
                              controller: passwordController,
                              label: "Password",
                              hint: "Enter your password",
                              icon: Icons.lock_outlined,
                              isPassword: true,
                              validator: validatePassword,
                            ),
                            const SizedBox(height: 24),
                            AnimatedSize(
                              duration: const Duration(milliseconds: 300),
                              child: error != null
                                  ? Container(
                                      margin: const EdgeInsets.only(bottom: 16),
                                      padding: const EdgeInsets.all(12),
                                      decoration: BoxDecoration(
                                        color: Colors.red.withValues(alpha: 0.12),
                                        borderRadius: BorderRadius.circular(16),
                                      ),
                                      child: Row(
                                        children: [
                                          const Icon(
                                            Icons.error_outline,
                                            color: Colors.red,
                                          ),
                                          const SizedBox(width: 12),
                                          Expanded(
                                            child: Text(
                                              error!,
                                              style: const TextStyle(
                                                color: Colors.red,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    )
                                  : const SizedBox.shrink(),
                            ),
                            isRegistering
                                ? Column(
                                    children: [
                                      DecoratedBox(
                                        decoration: BoxDecoration(
                                          gradient: const LinearGradient(
                                            colors: [
                                              AppTheme.spectralCoral,
                                              AppTheme.spectralMagenta,
                                            ],
                                            begin: Alignment.topLeft,
                                            end: Alignment.bottomRight,
                                          ),
                                          borderRadius: BorderRadius.circular(16),
                                          boxShadow: [
                                            BoxShadow(
                                              color: AppTheme.spectralMagenta.withValues(alpha: 0.18),
                                              blurRadius: 14,
                                              offset: const Offset(0, 6),
                                            ),
                                          ],
                                        ),
                                        child: ElevatedButton(
                                          onPressed: isLoading ? null : handleRegister,
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: Colors.transparent,
                                            shadowColor: Colors.transparent,
                                            foregroundColor: Colors.white,
                                            padding: const EdgeInsets.symmetric(vertical: 16),
                                            minimumSize: const Size.fromHeight(54),
                                            shape: RoundedRectangleBorder(
                                              borderRadius: BorderRadius.circular(16),
                                            ),
                                            textStyle: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 16,
                                              letterSpacing: 0.2,
                                            ),
                                            disabledForegroundColor: Colors.white.withValues(alpha: 0.6),
                                          ),
                                          child: const Text("Create Account"),
                                        ),
                                      ),
                                      const SizedBox(height: 12),
                                      OutlinedButton(
                                        onPressed: isLoading
                                            ? null
                                            : () => setState(() => isRegistering = false),
                                        style: OutlinedButton.styleFrom(
                                          foregroundColor: AppTheme.spectralCoral,
                                          padding: const EdgeInsets.symmetric(vertical: 16),
                                          minimumSize: const Size.fromHeight(54),
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(16),
                                          ),
                                          side: const BorderSide(
                                            color: AppTheme.spectralCoral,
                                            width: 2,
                                          ),
                                          textStyle: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 16,
                                            letterSpacing: 0.2,
                                          ),
                                          disabledForegroundColor: AppTheme.spectralCoral.withValues(alpha: 0.4),
                                        ),
                                        child: const Text(
                                          "Back to Login",
                                          style: TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold,
                                            color: AppTheme.spectralCoral,
                                          ),
                                        ),
                                      ),
                                    ],
                                  )
                                : _buildAnimatedButton(
                                    onPressed: isLoading
                                        ? null
                                        : handleLogin,
                                    isPrimary: true,
                                    child: isLoading
                                        ? const SizedBox(
                                            height: 20,
                                            width: 20,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                              valueColor: AlwaysStoppedAnimation<Color>(
                                                Colors.white,
                                              ),
                                            ),
                                          )
                                        : const Text(
                                            "Login",
                                            style: TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.bold,
                                              color: Colors.white,
                                            ),
                                          ),
                                  ),
                            const SizedBox(height: 12),
                            if (!isRegistering)
                              _buildAnimatedButton(
                                onPressed: isLoading
                                    ? null
                                    : () => setState(() => isRegistering = true),
                                isPrimary: false,
                                child: const Text(
                                  "Don't have an account? Register",
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: AppTheme.spectralCoral,
                                    decoration: TextDecoration.underline,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 40),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAnimatedBackground(bool isDark) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppTheme.spectralDarkPurple : Colors.white,
      ),
    );
  }

  List<Widget> _buildFloatingIcons(Color primaryColor, bool isDark) {
    // Define icon positions spread across the entire screen
    final List<List<double>> iconPositions = [
      // Top area
      [0.05, 0.08, 0],
      [0.85, 0.05, 1],
      [0.45, 0.03, 2],
      // Upper section
      [0.1, 0.18, 3],
      [0.75, 0.15, 4],
      [0.92, 0.22, 5],
      // Middle upper
      [0.02, 0.35, 6],
      [0.88, 0.38, 7],
      // Middle
      [0.05, 0.50, 8],
      [0.90, 0.52, 9],
      // Middle lower
      [0.08, 0.65, 0],
      [0.85, 0.68, 1],
      // Lower section
      [0.03, 0.78, 2],
      [0.92, 0.75, 3],
      [0.15, 0.85, 4],
      [0.80, 0.88, 5],
      // Bottom area
      [0.25, 0.92, 6],
      [0.70, 0.95, 7],
      [0.50, 0.90, 8],
      [0.05, 0.95, 9],
    ];

    // Use a variety of theme colors for the icons
    final List<Color> iconColors = [
      AppTheme.spectralMagenta,
      AppTheme.spectralCoral,
      AppTheme.spectralOrange,
      AppTheme.spectralPeach,
      AppTheme.spectralRed,
      AppTheme.primary,
      AppTheme.secondary,
      AppTheme.accent,
    ];
    return List.generate(iconPositions.length, (index) {
      final pos = iconPositions[index];
      final iconIndex = pos[2].toInt() % careerIcons.length;
      final size = 22.0 + (index % 4) * 6;
      final baseOpacity = 0.2 + (index % 3) * 0.1;
      final color = iconColors[index % iconColors.length].withValues(alpha: isDark ? 0.8 : 1.0);
      return AnimatedBuilder(
        animation: _floatingIconsController,
        builder: (context, child) {
          // Smooth floating motion without rotation
          final phase = index * 0.5;
          final xOffset =
              math.sin(_floatingIconsController.value * 2 * math.pi + phase) *
              15;
          final yOffset =
              math.cos(
                _floatingIconsController.value * 2 * math.pi + phase * 0.7,
              ) *
              20;
          return Positioned(
            left: MediaQuery.of(context).size.width * pos[0] + xOffset,
            top: MediaQuery.of(context).size.height * pos[1] + yOffset,
            child: Opacity(
              opacity: baseOpacity,
              child: Icon(
                careerIcons[iconIndex],
                size: size,
                color: color,
              ),
            ),
          );
        },
      );
    });
  }

  Widget _buildAnimatedPaths(Color primaryColor) {
    // isDark no longer needed
    // Use a list of colors for the animated paths
    final List<Color> pathColors = [
      AppTheme.spectralMagenta.withValues(alpha: 0.22),
      AppTheme.spectralCoral.withValues(alpha: 0.22),
      AppTheme.spectralOrange.withValues(alpha: 0.22),
      AppTheme.spectralPeach.withValues(alpha: 0.22),
      AppTheme.spectralRed.withValues(alpha: 0.22),
      AppTheme.primary.withValues(alpha: 0.22),
      AppTheme.secondary.withValues(alpha: 0.22),
      AppTheme.accent.withValues(alpha: 0.22),
    ];
    return AnimatedBuilder(
      animation: _pathController,
      builder: (context, child) {
        final color = pathColors[(((_pathController.value * pathColors.length).floor()) % pathColors.length)];
        return CustomPaint(
          size: MediaQuery.of(context).size,
          painter: RoadmapPathPainter(
            progress: _pathController.value,
            color: color,
          ),
        );
      },
    );
  }

  Widget _buildAnimatedTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    TextInputType? keyboardType,
    bool isPassword = false,
    String? Function(String?)? validator,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    const mutedMagenta = Color(0xFFC77DFF);
    const darkBg = Color(0xFF0F0B14);
    const softPeach = Color(0xFFF4A6C1);
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      obscureText: isPassword && !isPasswordVisible,
      style: TextStyle(color: isDark ? softPeach : AppTheme.neutral800),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        labelStyle: TextStyle(
          color: isDark ? mutedMagenta : AppTheme.spectralMagenta,
        ),
        hintStyle: TextStyle(
          color: isDark ? softPeach.withValues(alpha: 0.7) : AppTheme.neutral500,
        ),
        prefixIcon: Icon(
          icon,
          color: isDark ? mutedMagenta : AppTheme.spectralMagenta,
        ),
        suffixIcon: isPassword
            ? IconButton(
                icon: Icon(
                  isPasswordVisible ? Icons.visibility_off : Icons.visibility,
                  color: isDark ? mutedMagenta : AppTheme.spectralMagenta,
                ),
                onPressed: () {
                  setState(() => isPasswordVisible = !isPasswordVisible);
                },
              )
            : null,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(
            color: isDark ? mutedMagenta.withValues(alpha: 0.25) : AppTheme.spectralMagenta.withValues(alpha: 0.3),
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(
            color: isDark ? mutedMagenta.withValues(alpha: 0.18) : AppTheme.spectralMagenta.withValues(alpha: 0.3),
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(
            color: isDark ? mutedMagenta : AppTheme.spectralMagenta,
            width: 2,
          ),
        ),
        filled: true,
        fillColor: isDark ? darkBg.withValues(alpha: 0.7) : AppTheme.neutral50,
      ),
      validator: validator,
    );
  }

  Widget _buildAnimatedButton({
    required VoidCallback? onPressed,
    required bool isPrimary,
    required Widget child,
  }) {
    return SizedBox(
      width: double.infinity,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        child: isPrimary
            ? DecoratedBox(
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [
                      AppTheme.spectralCoral,
                      AppTheme.spectralMagenta,
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.spectralMagenta.withValues(alpha: 0.18),
                      blurRadius: 14,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: ElevatedButton(
                  onPressed: onPressed,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    minimumSize: const Size.fromHeight(54),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    textStyle: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      letterSpacing: 0.2,
                    ),
                    disabledForegroundColor: Colors.white.withValues(alpha: 0.6),
                  ),
                  child: child,
                ),
              )
            : OutlinedButton(
                onPressed: onPressed,
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppTheme.spectralCoral,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  minimumSize: const Size.fromHeight(54),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  side: const BorderSide(
                    color: AppTheme.spectralCoral,
                    width: 2,
                  ),
                  textStyle: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    letterSpacing: 0.2,
                  ),
                  disabledForegroundColor: AppTheme.spectralCoral.withValues(alpha: 0.4),
                ),
                child: child,
              ),
      ),
    );
  }
}

/// Custom painter for animated roadmap path lines in background
class RoadmapPathPainter extends CustomPainter {
  final double progress;
  final Color color;

  RoadmapPathPainter({required this.progress, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    // Draw multiple curved roadmap-like paths
    _drawPath1(canvas, size, paint);
    _drawPath2(canvas, size, paint);
    _drawPath3(canvas, size, paint);

    // Draw milestone dots along paths
    _drawMilestones(canvas, size, paint);
  }

  void _drawPath1(Canvas canvas, Size size, Paint paint) {
    final path = Path();
    path.moveTo(0, size.height * 0.3);
    path.quadraticBezierTo(
      size.width * 0.25,
      size.height * 0.1,
      size.width * 0.5,
      size.height * 0.25,
    );
    path.quadraticBezierTo(
      size.width * 0.75,
      size.height * 0.4,
      size.width,
      size.height * 0.2,
    );

    canvas.drawPath(path, paint);
  }

  void _drawPath2(Canvas canvas, Size size, Paint paint) {
    final path = Path();
    path.moveTo(0, size.height * 0.7);
    path.cubicTo(
      size.width * 0.2,
      size.height * 0.5,
      size.width * 0.4,
      size.height * 0.9,
      size.width * 0.6,
      size.height * 0.6,
    );
    path.quadraticBezierTo(
      size.width * 0.8,
      size.height * 0.4,
      size.width,
      size.height * 0.7,
    );

    canvas.drawPath(path, paint);
  }

  void _drawPath3(Canvas canvas, Size size, Paint paint) {
    final path = Path();
    path.moveTo(size.width * 0.1, size.height);
    path.quadraticBezierTo(
      size.width * 0.3,
      size.height * 0.7,
      size.width * 0.5,
      size.height * 0.85,
    );
    path.quadraticBezierTo(
      size.width * 0.7,
      size.height,
      size.width * 0.9,
      size.height * 0.75,
    );

    canvas.drawPath(path, paint);
  }

  void _drawMilestones(Canvas canvas, Size size, Paint paint) {
    final dotPaint = Paint()
      ..color = color.withValues(alpha: 0.3)
      ..style = PaintingStyle.fill;

    // Animated dots along paths
    final milestonePositions = [
      Offset(size.width * 0.15, size.height * 0.2),
      Offset(size.width * 0.35, size.height * 0.18),
      Offset(size.width * 0.55, size.height * 0.28),
      Offset(size.width * 0.75, size.height * 0.35),
      Offset(size.width * 0.25, size.height * 0.6),
      Offset(size.width * 0.45, size.height * 0.75),
      Offset(size.width * 0.65, size.height * 0.55),
      Offset(size.width * 0.85, size.height * 0.65),
    ];

    for (int i = 0; i < milestonePositions.length; i++) {
      final pulseProgress = (progress + i / milestonePositions.length) % 1.0;
      final radius = 4 + math.sin(pulseProgress * math.pi * 2) * 2;
      canvas.drawCircle(milestonePositions[i], radius, dotPaint);
    }
  }

  @override
  bool shouldRepaint(RoadmapPathPainter oldDelegate) {
    return oldDelegate.progress != progress || oldDelegate.color != color;
  }
}
