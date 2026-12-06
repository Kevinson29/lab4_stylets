import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'aesthetic_screen.dart';
import 'auth_screen.dart';
import 'database.dart';
import 'models.dart';
import 'theme.dart';
import 'theme_prefs.dart'; // <-- NEW IMPORT
import 'wardrobe_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 1. Initialize Database
  db = await AppDatabase.open();

  // 2. Load Saved Theme Preference from Keystore
  final initialTheme = await ThemePrefs.loadThemeMode();

  runApp(StyleApp(initialTheme: initialTheme));
}

class StyleApp extends StatefulWidget {
  const StyleApp({super.key, required this.initialTheme});
  final ThemeMode initialTheme;

  @override
  State<StyleApp> createState() => _StyleAppState();
}

class _StyleAppState extends State<StyleApp> {
  User? _user;
  bool _changingStyle = false;

  // Store the current theme mode (light or dark)
  late ThemeMode _themeMode = widget.initialTheme;

  void _onLogin(User u) => setState(() {
    _user = u;
    _changingStyle = false;
  });

  void _onAestheticSaved(String id) => setState(() {
    _user = User(_user!.id, _user!.email, id);
    _changingStyle = false;
  });

  void _logout() => setState(() => _user = null);

  // Toggle handler passed down to ALL screens
  void _toggleTheme() {
    setState(() {
      _themeMode = _themeMode == ThemeMode.dark
          ? ThemeMode.light
          : ThemeMode.dark;
    });
    // Save immediately to secure storage (Android Keystore)
    ThemePrefs.saveThemeMode(_themeMode);
  }

  @override
  Widget build(BuildContext context) {
    final a = aestheticById(_user?.aesthetic);
    final accent = a == null ? AppColors.brand : Color(a.color);

    Widget screen;
    if (_user == null) {
      // UPDATED HERE: Pass toggle function and state to Login Screen
      screen = AuthScreen(
        onLogin: _onLogin,
        onToggleTheme: _toggleTheme,
        isDarkMode: _themeMode == ThemeMode.dark,
      );
    } else if (_user!.aesthetic == null || _changingStyle) {
      screen = AestheticPickerScreen(
        user: _user!,
        onSaved: _onAestheticSaved,
        onCancel: _user!.aesthetic == null
            ? null
            : () => setState(() => _changingStyle = false),
        onLogout: _logout,
      );
    } else {
      screen = WardrobeScreen(
        key: ValueKey('${_user!.id}-${_user!.aesthetic}'),
        user: _user!,
        onChangeStyle: () => setState(() => _changingStyle = true),
        onLogout: _logout,
        onToggleTheme: _toggleTheme, // <-- PASS TOGGLE FUNCTION
        isDarkMode: _themeMode == ThemeMode.dark, // <-- PASS CURRENT STATE
      );
    }

    return MaterialApp(
      title: 'StyleTS',
      debugShowCheckedModeBanner: false,

      // Generate two distinct themes: one for Light mode, one for Dark mode.
      theme: appTheme(accent, brightness: Brightness.light),
      darkTheme: appTheme(accent, brightness: Brightness.dark),

      // This tells Flutter which of the two above to use right now.
      themeMode: _themeMode,

      builder: (context, child) => AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light.copyWith(
          statusBarColor: Colors.transparent,
          systemNavigationBarColor: AppColors.bg,
          systemNavigationBarIconBrightness: Brightness.light,
        ),
        child: child!,
      ),
      home: AnimatedSwitcher(
        duration: const Duration(milliseconds: 350),
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeInCubic,
        transitionBuilder: (child, animation) => FadeTransition(
          opacity: animation,
          child: SlideTransition(
            position: Tween(begin: const Offset(0, 0.03), end: Offset.zero)
                .animate(animation),
            child: child,
          ),
        ),
        child: screen,
      ),
    );
  }
}