
import 'package:flutter/material.dart';
import 'dart:math' as math;
import 'login_screen.dart'; // For RoadmapPathPainter
import '../theme/app_theme.dart';

class SplashScreen extends StatefulWidget {
  final VoidCallback onAnimationComplete;
  const SplashScreen({super.key, required this.onAnimationComplete});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with TickerProviderStateMixin {
    late AnimationController _sparkleController;
  late AnimationController _floatingIconsController;
  late AnimationController _pulseController;
  late AnimationController _pathController;
  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    _sparkleController = AnimationController(
      duration: const Duration(seconds: 4),
      vsync: this,
    )..repeat(reverse: true);
    super.initState();
    _floatingIconsController = AnimationController(
      duration: const Duration(seconds: 30),
      vsync: this,
    )..repeat();
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 2500),
      vsync: this,
    )..repeat(reverse: true);
    _pathController = AnimationController(
      duration: const Duration(seconds: 8),
      vsync: this,
    )..repeat();
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 700),
      vsync: this,
    );
    _fadeAnimation = CurvedAnimation(parent: _fadeController, curve: Curves.easeInOut);
    // Timer to start fade out
    Future.delayed(const Duration(seconds: 3), () async {
      if (mounted) {
        await _fadeController.forward();
        if (mounted) widget.onAnimationComplete();
      }
    });
  }

  Widget _buildAnimatedBackground(bool isDark) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF2D1B3D) : Colors.white,
      ),
    );
  }

  List<Widget> _buildFloatingIcons(bool isDark) {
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
    final List<List<double>> iconPositions = [
      [0.05, 0.08, 0], [0.85, 0.05, 1], [0.45, 0.03, 2],
      [0.1, 0.18, 3], [0.75, 0.15, 4], [0.92, 0.22, 5],
      [0.02, 0.35, 6], [0.88, 0.38, 7], [0.05, 0.50, 8], [0.90, 0.52, 9],
      [0.08, 0.65, 0], [0.85, 0.68, 1], [0.03, 0.78, 2], [0.92, 0.75, 3],
      [0.15, 0.85, 4], [0.80, 0.88, 5], [0.25, 0.92, 6], [0.70, 0.95, 7],
      [0.50, 0.90, 8], [0.05, 0.95, 9],
    ];
    final List<Color> iconColors = [
      const Color(0xFF7B1E4A),
      const Color(0xFFD64545),
      const Color(0xFFE8785A),
      const Color(0xFFFAAB6E),
      const Color(0xFF3B82F6),
      const Color(0xFF10B981),
      const Color(0xFFF59E0B),
      const Color(0xFF8B5CF6),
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
          final phase = index * 0.5;
          final xOffset = math.sin(_floatingIconsController.value * 2 * math.pi + phase) * 15;
          final yOffset = math.cos(_floatingIconsController.value * 2 * math.pi + phase * 0.7) * 20;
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
  Widget _buildAnimatedPaths() {
    final List<Color> pathColors = [
      const Color(0xFF7B1E4A).withValues(alpha: 0.22),
      const Color(0xFFD64545).withValues(alpha: 0.22),
      const Color(0xFFE8785A).withValues(alpha: 0.22),
      const Color(0xFFFAAB6E).withValues(alpha: 0.22),
      const Color(0xFF3B82F6).withValues(alpha: 0.22),
      const Color(0xFF10B981).withValues(alpha: 0.22),
      const Color(0xFFF59E0B).withValues(alpha: 0.22),
      const Color(0xFF8B5CF6).withValues(alpha: 0.22),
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
  // Animation controllers

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    // Spectral Dark palette
    const softPeach = Color(0xFFF4A6C1);
    return Scaffold(
      body: FadeTransition(
        opacity: Tween<double>(begin: 1.0, end: 0.0).animate(_fadeAnimation),
        child: Stack(
          children: [
            // Gradient overlay
            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: isDark
                        ? [
                            Colors.transparent,
                            Colors.transparent,
                          ]
                        : [
                            AppTheme.spectralMagenta.withValues(alpha: 0.12),
                            AppTheme.spectralOrange.withValues(alpha: 0.10),
                            Colors.white.withValues(alpha: 0.05),
                          ],
                  ),
                ),
              ),
            ),
            _buildAnimatedBackground(isDark),
            ..._buildFloatingIcons(isDark),
            _buildAnimatedPaths(),
            // Animated sparkles
            ..._buildAnimatedSparkles(),
            SafeArea(
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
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
                      'Your Career, Your Path',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w500,
                        color: isDark ? softPeach : AppTheme.primary,
                        letterSpacing: 1.0,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Helper: Animated sparkles
  List<Widget> _buildAnimatedSparkles() {
    final List<Offset> sparklePositions = [
      const Offset(0.15, 0.22),
      const Offset(0.85, 0.18),
      const Offset(0.25, 0.75),
      const Offset(0.75, 0.82),
      const Offset(0.5, 0.12),
      const Offset(0.5, 0.88),
    ];
    final List<Color> sparkleColors = [
      AppTheme.spectralMagenta,
      AppTheme.spectralCoral,
      AppTheme.spectralOrange,
      AppTheme.accent,
      Colors.white,
      AppTheme.primary,
    ];
    return List.generate(sparklePositions.length, (i) {
      return AnimatedBuilder(
        animation: _sparkleController,
        builder: (context, child) {
          final double sparkleScale = 0.7 + 0.5 * math.sin(_sparkleController.value * 2 * math.pi + i);
          final double sparkleOpacity = 0.5 + 0.5 * math.cos(_sparkleController.value * 2 * math.pi + i * 0.7);
          return Positioned(
            left: MediaQuery.of(context).size.width * sparklePositions[i].dx,
            top: MediaQuery.of(context).size.height * sparklePositions[i].dy,
            child: Opacity(
              opacity: sparkleOpacity,
              child: Transform.scale(
                scale: sparkleScale,
                child: Icon(
                  Icons.star,
                  size: 18 + 8 * sparkleScale,
                  color: sparkleColors[i % sparkleColors.length],
                ),
              ),
            ),
          );
        },
      );
    });
  }
}
