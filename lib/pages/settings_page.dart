import 'package:flutter/material.dart';
import '../constants.dart';

class SettingsPage extends StatefulWidget {
  final ThemeMode themeMode;
  final ValueChanged<ThemeMode> onThemeChanged;
  const SettingsPage({Key? key, required this.themeMode, required this.onThemeChanged}) : super(key: key);

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  late ThemeMode _selectedMode;

  @override
  void initState() {
    super.initState();
    _selectedMode = widget.themeMode;
  }

  @override
  void didUpdateWidget(covariant SettingsPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.themeMode != oldWidget.themeMode) {
      setState(() {
        _selectedMode = widget.themeMode;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background(context),
      body: Center(
        child: Stack(
          children: [
            SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 60.0),
                child: Container(
                  decoration: BoxDecoration(
                    color: AppColors.card(context),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: [
                          IconButton(
                            icon: Icon(Icons.arrow_back, color: AppColors.white(context)),
                            onPressed: () {
                              Navigator.of(context).pop();
                            },
                          ),
                          const SizedBox(width: 8),
                          Text('Settings',
                            style: TextStyle(
                              color: AppColors.white(context),
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      Text('Theme', style: Theme.of(context).textTheme.titleMedium?.copyWith(color: AppColors.white(context), fontWeight: FontWeight.bold)),
                      const SizedBox(height: 16),
                      _buildThemeRadio(context, 'System', ThemeMode.system),
                      const SizedBox(height: 8),
                      _buildThemeRadio(context, 'Light', ThemeMode.light),
                      const SizedBox(height: 8),
                      _buildThemeRadio(context, 'Dark', ThemeMode.dark),
                      const SizedBox(height: 32),
                      Divider(thickness: 1, height: 1, color: AppColors.white54(context)),
                      const SizedBox(height: 32),
                      Text('More settings coming soon...', style: TextStyle(color: AppColors.white54(context))),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildThemeRadio(BuildContext context, String label, ThemeMode mode) {
    return RadioListTile<ThemeMode>(
      title: Text(label, style: TextStyle(color: AppColors.white(context))),
      value: mode,
      groupValue: _selectedMode,
      onChanged: (val) {
        if (val != null) {
          setState(() {
            _selectedMode = val;
          });
          widget.onThemeChanged(val);
        }
      },
      activeColor: kRedAccent,
      tileColor: AppColors.inputFill(context),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 0),
    );
  }
}