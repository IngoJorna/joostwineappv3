
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'pages/settings_page.dart';
import 'pages/profile_page.dart';
import 'pages/wine_list_page.dart';
import 'pages/login_page.dart';
import 'constants.dart';

// Wrapper to handle async user loading for ProfilePage
class _ProfilePageWrapperState extends State<ProfilePageWrapper> {
  String? _username;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  Future<void> _loadUser() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final username = prefs.getString('username') ?? '';
      setState(() {
        _username = username;
        _loading = false;
      });
    } catch (e) {
      setState(() { _loading = false; });
    }
  }

  void _showError(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading || _username == null) {
      return const Center(child: CircularProgressIndicator());
    }
    return ProfilePage(
      username: _username!,
    );
  }
}

void main() {
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  int? _userId;
  bool _loading = true;
  ThemeMode _themeMode = ThemeMode.system;

  @override
  void initState() {
    super.initState();
    _loadPrefs();
  }

  Future<void> _loadPrefs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      setState(() {
        _userId = prefs.getInt('userId');
        final themeString = prefs.getString('themeMode') ?? 'system';
        _themeMode = _themeModeFromString(themeString);
        _loading = false;
      });
    } catch (e) {
      setState(() { _loading = false; });
    }
  }

  void _onLoginSuccess() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      setState(() {
        _userId = prefs.getInt('userId');
      });
    } catch (e) {}
  }

  void _setThemeMode(ThemeMode mode) async {
    setState(() {
      _themeMode = mode;
    });
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('themeMode', _themeModeToString(mode));
  }

  ThemeMode _themeModeFromString(String s) {
    switch (s) {
      case 'light': return ThemeMode.light;
      case 'dark': return ThemeMode.dark;
      default: return ThemeMode.system;
    }
  }
  String _themeModeToString(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.light: return 'light';
      case ThemeMode.dark: return 'dark';
      default: return 'system';
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Wine List',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.red, brightness: Brightness.light),
        floatingActionButtonTheme: const FloatingActionButtonThemeData(
          backgroundColor: Colors.red,
          foregroundColor: Colors.white,
        ),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.red, brightness: Brightness.dark),
        floatingActionButtonTheme: const FloatingActionButtonThemeData(
          backgroundColor: Colors.red,
          foregroundColor: Colors.white,
        ),
      ),
      themeMode: _themeMode,
      home: _loading
          ? const Scaffold(body: Center(child: CircularProgressIndicator()))
          : (_userId == null
              ? LoginPage(onLoginSuccess: _onLoginSuccess)
              : HomePage(userId: _userId!, themeMode: _themeMode, onThemeChanged: _setThemeMode)),
    );
  }
}

class HomePage extends StatelessWidget {
  final int userId;
  final ThemeMode themeMode;
  final ValueChanged<ThemeMode> onThemeChanged;
  const HomePage({super.key, required this.userId, required this.themeMode, required this.onThemeChanged});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.background(context),
        elevation: 0,
        scrolledUnderElevation: 0, // Prevents color/elevation change on scroll
        surfaceTintColor: Colors.transparent, // Prevents Material 3 overlay
        automaticallyImplyLeading: false,
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                const SizedBox(width: 8),
                IconButton(
                  icon: Icon(Icons.settings, color: AppColors.white(context)),
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => SettingsPage(themeMode: themeMode, onThemeChanged: onThemeChanged),
                      ),
                    );
                  },
                ),
              ],
            ),
            Text(
              'JWA',
              style: TextStyle(
                color: AppColors.white(context),
                fontSize: 22,
                fontWeight: FontWeight.bold,
                letterSpacing: 2.5,
              ),
            ),
            Row(
              children: [
                IconButton(
                  icon: Icon(Icons.person, color: AppColors.white(context)),
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => ProfilePageWrapper(userId: userId),
                      ),
                    );
                  },
                ),
                const SizedBox(width: 8),
              ],
            ),
          ],
        ),
        centerTitle: true,
      ),
      body: WineListPage(userId: userId),
    );
  }
}

// Wrapper to handle async user loading for ProfilePage
class ProfilePageWrapper extends StatefulWidget {
  final int userId;
  const ProfilePageWrapper({super.key, required this.userId});

  @override
  State<ProfilePageWrapper> createState() => _ProfilePageWrapperState();
}

// End of file