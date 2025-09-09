import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'db/wine_database.dart';
import 'pages/login_page.dart';
import 'pages/profile_page.dart';
import 'pages/wine_list_page.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {

  void _showError(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
    }
  }
  int? _userId;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _checkLogin();
  }

  Future<void> _checkLogin() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      setState(() {
        _userId = prefs.getInt('userId');
        _loading = false;
      });
    } catch (e) {
      _showError('Failed to check login.');
      setState(() { _loading = false; });
    }
  }

  void _onLoginSuccess() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      setState(() {
        _userId = prefs.getInt('userId');
      });
    } catch (e) {
      _showError('Failed to complete login.');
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
        scaffoldBackgroundColor: Colors.black,
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.red,
          foregroundColor: Colors.white,
          elevation: 0,
        ),
        floatingActionButtonTheme: const FloatingActionButtonThemeData(
          backgroundColor: Colors.red,
          foregroundColor: Colors.white,
        ),
  splashColor: Colors.transparent,
  highlightColor: Colors.transparent,
  splashFactory: NoSplash.splashFactory,
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.red, brightness: Brightness.dark),
        scaffoldBackgroundColor: Colors.black,
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.red,
          foregroundColor: Colors.white,
          elevation: 0,
        ),
        floatingActionButtonTheme: const FloatingActionButtonThemeData(
          backgroundColor: Colors.red,
          foregroundColor: Colors.white,
        ),
  splashColor: Colors.transparent,
  highlightColor: Colors.transparent,
  splashFactory: NoSplash.splashFactory,
      ),
      themeMode: ThemeMode.system,
    home: _loading
      ? const Scaffold(body: Center(child: CircularProgressIndicator()))
      : (_userId == null
        ? LoginPage(onLoginSuccess: _onLoginSuccess)
        : HomePage(userId: _userId!)),
    );
  }
}


class HomePage extends StatefulWidget {
  final int userId;
  const HomePage({super.key, required this.userId});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _selectedIndex = 0;
  late final List<Widget> _pages;
  late final PageController _pageController;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    _pages = [
      WineListPage(userId: widget.userId),
      ProfilePageWrapper(userId: widget.userId),
    ];
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
    _pageController.animateToPage(index, duration: const Duration(milliseconds: 400), curve: Curves.easeInOut);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: PageView(
        controller: _pageController,
        physics: const NeverScrollableScrollPhysics(),
        children: _pages,
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: Color(0xFF181818), // match scaffold background
        ),
        child: BottomNavigationBar(
          backgroundColor: Color(0xFF181818),
          selectedItemColor: Colors.red,
          unselectedItemColor: Colors.white70,
          currentIndex: _selectedIndex,
          onTap: _onItemTapped,
          type: BottomNavigationBarType.fixed,
          selectedLabelStyle: const TextStyle(fontWeight: FontWeight.bold),
          unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.normal),
          items: [
            BottomNavigationBarItem(
              icon: Container(
                decoration: BoxDecoration(
                  color: _selectedIndex == 0 ? const Color(0xFF2C2C2C) : Colors.transparent,
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                child: Icon(Icons.list, color: _selectedIndex == 0 ? Colors.red : Colors.white70),
              ),
              label: 'Wine List',
            ),
            BottomNavigationBarItem(
              icon: Container(
                decoration: BoxDecoration(
                  color: _selectedIndex == 1 ? const Color(0xFF2C2C2C) : Colors.transparent,
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                child: Icon(Icons.person, color: _selectedIndex == 1 ? Colors.red : Colors.white70),
              ),
              label: 'Profile',
            ),
          ],
        ),
      ),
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

class _ProfilePageWrapperState extends State<ProfilePageWrapper> {
  void _showError(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
    }
  }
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
      final user = await WineDatabase.getUserByUsername(username);
      setState(() {
        _username = user?.username;
        _loading = false;
      });
    } catch (e) {
      _showError('Failed to load user.');
      setState(() { _loading = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading || _username == null) {
      return const Center(child: CircularProgressIndicator());
    }
    return ProfilePage(
      username: _username!,
      onLogout: () async {
        try {
          final prefs = await SharedPreferences.getInstance();
          await prefs.clear();
          // ignore: use_build_context_synchronously
          Navigator.of(context).popUntil((route) => route.isFirst);
          // ignore: use_build_context_synchronously
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (context) => LoginPage(onLoginSuccess: () {})),
          );
        } catch (e) {
          _showError('Logout failed.');
        }
      },
    );
  }
}