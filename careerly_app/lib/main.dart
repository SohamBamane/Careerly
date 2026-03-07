import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'screens/login_screen.dart';
import 'screens/splash_screen.dart';
import 'screens/dashboard_screen.dart';
import 'theme/app_theme.dart';
import 'services/theme_service.dart';
import 'services/auth_service.dart';
import 'services/notification_service.dart';
import 'services/api_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: ".env");
  await ThemeService.init();
  await NotificationService.init();
  await ApiService.initializeBaseUrl();
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> with WidgetsBindingObserver {
  late bool _isDarkMode;
  bool _isCheckingAuth = true;
  bool _showSplash = true;
  bool _isLoggedIn = false;
  String _userName = '';

  @override
  void initState() {
    super.initState();
    _isDarkMode = ThemeService.isDarkMode();
    WidgetsBinding.instance.addObserver(this);
    _checkAuthStatus();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  /// Update activity when app resumes
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      if (_isLoggedIn) {
        AuthService.updateActivity();
      }
      // Re-check authentication status when app resumes
      _checkAuthStatus();
    }
  }

  /// Check if user is already logged in
  Future<void> _checkAuthStatus() async {
    final isLoggedIn = await AuthService.isLoggedIn();
    String userName = '';
    
    if (isLoggedIn) {
      // Update activity on app start
      await AuthService.updateActivity();
      // Get user name
      final user = await AuthService.getUser();
      userName = user?['name'] ?? 'User';
    }
    
    setState(() {
      _isLoggedIn = isLoggedIn;
      _userName = userName;
      _isCheckingAuth = false;
    });
  }

  void _toggleTheme() {
    setState(() {
      _isDarkMode = !_isDarkMode;
      ThemeService.setDarkMode(_isDarkMode);
    });
  }

  void _handleLogout() {
    // Reset authentication state
    setState(() {
      _isLoggedIn = false;
      _userName = '';
      _isCheckingAuth = false;
    });
  }

  void _handleLoginSuccess() {
    // Re-check authentication status when user successfully logs in
    _checkAuthStatus();
  }

  @override
  Widget build(BuildContext context) {
    Widget mainScreen;
    if (_isCheckingAuth) {
      mainScreen = const _LoadingScreen();
    } else if (_isLoggedIn) {
      mainScreen = DashboardScreen(
        onThemeToggle: _toggleTheme,
        isDarkMode: _isDarkMode,
        userName: _userName,
        onLogout: _handleLogout,
      );
    } else {
      mainScreen = LoginScreen(
        onThemeToggle: _toggleTheme,
        isDarkMode: _isDarkMode,
        onLoginSuccess: _handleLoginSuccess,
      );
    }

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Careerly',
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: _isDarkMode ? ThemeMode.dark : ThemeMode.light,
      home: AnimatedSwitcher(
        duration: const Duration(milliseconds: 700),
        switchInCurve: Curves.easeInOut,
        switchOutCurve: Curves.easeInOut,
        child: _showSplash
            ? SplashScreen(
                key: const ValueKey('splash'),
                onAnimationComplete: () {
                  setState(() {
                    _showSplash = false;
                  });
                },
              )
            : mainScreen,
      ),
    );
  }
}

/// Simple loading screen while checking auth (after splash)
class _LoadingScreen extends StatelessWidget {
  const _LoadingScreen();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: CircularProgressIndicator(
          color: Theme.of(context).primaryColor,
        ),
      ),
    );
  }
}
