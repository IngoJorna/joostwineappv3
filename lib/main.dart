
import 'package:flutter/material.dart';
import 'pages/settings_page.dart';
import 'pages/profile_page.dart';
import 'pages/wine_list_page.dart';
import 'constants.dart';



void main() {
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  ThemeMode _themeMode = ThemeMode.system;

  void _setThemeMode(ThemeMode mode) {
    setState(() {
      _themeMode = mode;
    });
    // Optionally persist theme mode if desired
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
      home: HomePage(themeMode: _themeMode, onThemeChanged: _setThemeMode),
    );
  }
}



class HomePage extends StatefulWidget {
  final ThemeMode themeMode;
  final ValueChanged<ThemeMode> onThemeChanged;
  const HomePage({super.key, required this.themeMode, required this.onThemeChanged});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final GlobalKey<WineListPageState> _wineListKey = GlobalKey<WineListPageState>();

  void _handleWinesImported() {
    // Call reload on WineListPage
    _wineListKey.currentState?.loadWines();
  }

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
                        builder: (context) => SettingsPage(
                          themeMode: widget.themeMode,
                          onThemeChanged: widget.onThemeChanged,
                          onWinesImported: _handleWinesImported,
                        ),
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
                        builder: (context) => const ProfilePage(),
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
      body: WineListPage(key: _wineListKey),
    );
  }
}



// End of file