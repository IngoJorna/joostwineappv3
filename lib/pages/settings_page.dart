import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:csv/csv.dart';
import 'dart:io';
import '../constants.dart';
import '../db/wine_database.dart';

class SettingsPage extends StatefulWidget {
  final ThemeMode themeMode;
  final ValueChanged<ThemeMode> onThemeChanged;
  final VoidCallback? onWinesImported;
  const SettingsPage({super.key, required this.themeMode, required this.onThemeChanged, this.onWinesImported});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {

  late ThemeMode _selectedMode;
  String? _csvImportStatus;
  bool _isImporting = false;

  Future<bool> _validateAndInsertCsv(List<List<dynamic>> csvRows) async {
    if (csvRows.isEmpty) return false;
    final header = csvRows.first;
    // Validate header
    if (!WineDatabase.isCsvHeaderCompatible(header)) {
      return false;
    }
    // Map CSV rows to Wine objects
    final wines = <Wine>[];
    for (int i = 1; i < csvRows.length; i++) {
      final row = csvRows[i];
      if (row.length < header.length) continue; // skip incomplete rows
      final map = <String, dynamic>{};
      for (int j = 0; j < header.length; j++) {
        map[header[j].toString()] = row[j];
      }
      try {
        // Normalize kind: treat 'Rosé' and 'rose' as 'Rose'
        String kind = (map['kind'] ?? '').toString().trim();
        if (kind.toLowerCase() == 'rosé' || kind.toLowerCase() == 'rose') {
          kind = 'Rose';
        }
        wines.add(Wine(
          name: map['name'] ?? '',
          year: int.tryParse(map['year'].toString()) ?? 0,
          price: double.tryParse(map['price'].toString()) ?? 0.0,
          kind: kind,
          type: map['type'] ?? '',
          winery: map['winery'] ?? '',
          grape: map['grape'] ?? '',
          region: map['region'] ?? '',
          country: map['country'] ?? '',
          storage: map['storage'] ?? '',
          amount: int.tryParse(map['amount'].toString()) ?? 1,
          comment: map['comment'] ?? '',
          imageFront: map['imageFront']?.toString(),
          imageBack: map['imageBack']?.toString(),
        ));
      } catch (_) {
        // skip invalid row
      }
    }
    if (wines.isEmpty) return false;
    final inserted = await WineDatabase.insertWinesBulk(wines);
    if (inserted > 0 && widget.onWinesImported != null) {
      widget.onWinesImported!();
    }
    return inserted > 0;
  }

  Future<void> _importCsv() async {
    setState(() {
      _isImporting = true;
      _csvImportStatus = null;
    });
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(type: FileType.custom, allowedExtensions: ['csv']);
      if (result != null && result.files.single.path != null) {
        final file = File(result.files.single.path!);
        final csvString = await file.readAsString();
        final csvRows = const CsvToListConverter().convert(csvString, eol: '\n');
        // TODO: Validate and insert into SQLite
        bool valid = await _validateAndInsertCsv(csvRows);
        setState(() {
          _csvImportStatus = valid ? 'Success: CSV imported!' : 'Error: CSV not compatible with database.';
        });
      } else {
        setState(() {
          _csvImportStatus = 'No file selected.';
        });
      }
    } catch (e) {
      setState(() {
        _csvImportStatus = 'Error: [31m${e.toString()}[0m';
      });
    } finally {
      setState(() {
        _isImporting = false;
      });
    }
  }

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
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Top block: Header
                Container(
                  decoration: BoxDecoration(
                    color: AppColors.card(context),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          IconButton(
                            icon: Icon(Icons.arrow_back, color: AppColors.white(context)),
                            onPressed: () {
                              Navigator.of(context).pop();
                            },
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Settings',
                            style: TextStyle(
                              color: AppColors.white(context),
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      // You can add an optional icon or action here if needed
                    ],
                  ),
                ),
                const SizedBox(height: 32),
                // Theme options block (single, not duplicated)
                Container(
                  decoration: BoxDecoration(
                    color: AppColors.card(context),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'Theme',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              color: AppColors.white(context),
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      const SizedBox(height: 16),
                      _buildThemeRadio(context, 'System', ThemeMode.system),
                      const SizedBox(height: 8),
                      _buildThemeRadio(context, 'Light', ThemeMode.light),
                      const SizedBox(height: 8),
                      _buildThemeRadio(context, 'Dark', ThemeMode.dark),
                    ],
                  ),
                ),
                const SizedBox(height: 32),
                // CSV Import block (below theme, improved UI)
                Container(
                  decoration: BoxDecoration(
                    color: AppColors.card(context),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'Import Wines from CSV',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              color: AppColors.white(context),
                              fontWeight: FontWeight.bold,
                            ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
                      Center(
                        child: SizedBox(
                          width: 220,
                          height: 48,
                          child: OutlinedButton(
                            onPressed: _isImporting ? null : _importCsv,
                            style: OutlinedButton.styleFrom(
                              backgroundColor: _isImporting ? AppColors.inputFill(context) : AppColors.card(context),
                              side: BorderSide(color: Theme.of(context).colorScheme.primary, width: 2),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                              elevation: 0,
                              padding: const EdgeInsets.symmetric(horizontal: 18),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.upload_file, color: Theme.of(context).colorScheme.primary, size: 22),
                                const SizedBox(width: 10),
                                Text(
                                  _isImporting ? 'Importing...' : 'Select CSV File',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                    color: Theme.of(context).colorScheme.primary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      if (_csvImportStatus != null) ...[
                        const SizedBox(height: 16),
                        Center(
                          child: Text(
                            _csvImportStatus!,
                            style: TextStyle(
                              color: _csvImportStatus!.contains('Success')
                                  ? Colors.green
                                  : Colors.red,
                              fontWeight: FontWeight.w600,
                              fontSize: 15,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                // ...existing code...
              ],
            ),
          ),
        ),
      ),
    );

  }

  Widget _buildThemeRadio(BuildContext context, String label, ThemeMode mode) {
    final bool selected = _selectedMode == mode;
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () {
        setState(() {
          _selectedMode = mode;
        });
        widget.onThemeChanged(mode);
      },
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.inputFill(context),
          borderRadius: BorderRadius.circular(16),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
        child: Row(
          children: [
            _RelaxedThemeIndicator(selected: selected),
            const SizedBox(width: 24),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  color: AppColors.white(context),
                  fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
                  fontSize: 18,
                  letterSpacing: 0.2,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

}

class _RelaxedThemeIndicator extends StatelessWidget {
  final bool selected;
  const _RelaxedThemeIndicator({required this.selected});

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: selected ? kRedAccent.withOpacity(0.12) : Colors.transparent,
        border: Border.all(
          color: selected ? kRedAccent : AppColors.white(context).withOpacity(0.35),
          width: selected ? 3 : 2,
        ),
        boxShadow: selected
            ? [
                BoxShadow(
                  color: kRedAccent.withOpacity(0.10),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ]
            : [],
      ),
      child: selected
          ? Center(
              child: Container(
                width: 14,
                height: 14,
                decoration: BoxDecoration(
                  color: kRedAccent,
                  shape: BoxShape.circle,
                ),
              ),
            )
          : null,
    );
  }
}