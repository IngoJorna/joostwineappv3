import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import 'package:file_picker/file_picker.dart';
import 'package:csv/csv.dart';
import 'dart:io';
import 'package:joostwineappv3/core/constants/color_constants.dart';
import 'package:joostwineappv3/data/models/wines.dart';
import 'package:joostwineappv3/data/repositories/wine_repository.dart';
import 'package:go_router/go_router.dart';

  Future<void> _exportWineListAsCsv(BuildContext context) async {
    try {
      // Fetch all wines
      final wines = await WineRepository.getWines();
      if (wines.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('No wines to export.')),
        );
        return;
      }
      // Prepare CSV header
      final header = [
        'name', 'year', 'price', 'kind', 'type', 'winery', 'grape',
        'region', 'country', 'storage', 'amount', 'comment', 'imageFront', 'imageBack'
      ];
      // Prepare CSV rows
      final rows = [
        header,
        ...wines.map((wine) => [
          wine.name,
          wine.year,
          wine.price,
          wine.kind,
          wine.type,
          wine.winery,
          wine.grape,
          wine.region,
          wine.country,
          wine.storage,
          wine.amount,
          wine.comment,
          wine.imageFront ?? '',
          wine.imageBack ?? '',
        ])
      ];
      final csvString = const ListToCsvConverter().convert(rows);
      // Save CSV to temp file
      final tempDir = Directory.systemTemp;
      final file = await File('${tempDir.path}/wine_list.csv').writeAsString(csvString);
      // Share CSV file
      // ignore: use_build_context_synchronously
      await Share.shareXFiles([XFile(file.path)], text: 'Wine list export');
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error exporting CSV: ${e.toString()}')),
      );
    }
  }

class SettingsPage extends StatefulWidget {
  final ThemeMode themeMode;
  final ValueChanged<ThemeMode> onThemeChanged;
  final VoidCallback? onWinesImported;
  const SettingsPage({super.key, required this.themeMode, required this.onThemeChanged, this.onWinesImported});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  int? _parseYear(dynamic value) {
    if (value == null) return null;
    final str = value.toString();
    final intVal = int.tryParse(str);
    if (intVal != null) return intVal;
    final doubleVal = double.tryParse(str);
    if (doubleVal != null) return doubleVal.round();
    return null;
  }

  late ThemeMode _selectedMode;
  String? _csvImportStatus;
  bool _isImporting = false;

  Future<bool> _validateAndInsertCsv(List<List<dynamic>> csvRows) async {
    if (csvRows.isEmpty) return false;
    final header = csvRows.first;
    // Validate header
    if (!WineRepository.isCsvHeaderCompatible(header)) {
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
          shop: map['shop']?.toString(),
          qualification: map['qualification']?.toString(),
          size: map['size'] != null ? double.tryParse(map['size'].toString()) : null,
          shelfLifeStart: map['shelfLifeStart'] != null ? _parseYear(map['shelfLifeStart']) : null,
          shelfLifeEnd: map['shelfLifeEnd'] != null ? _parseYear(map['shelfLifeEnd']) : null,
        ));
      } catch (_) {
        // skip invalid row
      }
    }
    if (wines.isEmpty) return false;
    final inserted = await WineRepository.insertWinesBulk(wines);
    if (inserted > 0 && widget.onWinesImported != null) {
      widget.onWinesImported!();
    }
    return inserted > 0;
  }

  Future<void> _importCsv() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF232323),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Import Wines', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        content: const Text(
          'Importing will delete your current wine list and replace it with the imported wines. This cannot be undone. Continue?',
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel', style: TextStyle(color: Colors.white)),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Import', style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
    if (confirm != true) return;
    setState(() {
      _isImporting = true;
      _csvImportStatus = null;
    });
    try {
      // Clear all wines before importing
      await WineRepository.clearAllWines();
      FilePickerResult? result = await FilePicker.platform.pickFiles(type: FileType.custom, allowedExtensions: ['csv']);
      if (result != null && result.files.single.path != null) {
        final file = File(result.files.single.path!);
        final csvString = await file.readAsString();
        final csvRows = const CsvToListConverter().convert(csvString, eol: '\n');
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
        _csvImportStatus = 'Error: ${e.toString()}';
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
                              context.pop();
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
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.08),
                        blurRadius: 18,
                        offset: const Offset(0, 6),
                      ),
                    ],
                    border: Border.all(
                      color: AppColors.white(context).withOpacity(0.08),
                      width: 1.2,
                    ),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'Theme',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              color: AppColors.white(context),
                              fontWeight: FontWeight.bold,
                              letterSpacing: 0.2,
                            ),
                      ),
                      const SizedBox(height: 18),
                      ...ThemeMode.values.map((mode) {
                        final isSelected = _selectedMode == mode;
                        String label;
                        switch (mode) {
                          case ThemeMode.system:
                            label = 'System';
                            break;
                          case ThemeMode.light:
                            label = 'Light';
                            break;
                          case ThemeMode.dark:
                            label = 'Dark';
                            break;
                        }
                        return Container(
                          margin: const EdgeInsets.symmetric(vertical: 6),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? Color(0xFFD32F2F).withOpacity(0.13)
                                : AppColors.card(context),
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: isSelected
                                ? [
                                    BoxShadow(
                                      color: Color(0xFFD32F2F).withOpacity(0.18),
                                      blurRadius: 10,
                                      offset: const Offset(0, 2),
                                    ),
                                  ]
                                : [],
                            border: Border.all(
                              color: isSelected
                                  ? Color(0xFFD32F2F)
                                  : Colors.transparent,
                              width: isSelected ? 1.5 : 1.0,
                            ),
                          ),
                          child: RadioListTile<ThemeMode>(
                            value: mode,
                            groupValue: _selectedMode,
                            onChanged: (newMode) {
                              setState(() {
                                _selectedMode = newMode!;
                              });
                              widget.onThemeChanged(newMode!);
                            },
                            title: Text(label,
                                style: TextStyle(
                                  color: AppColors.white(context),
                                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                                  fontSize: 17,
                                )),
                            activeColor: Color(0xFFD32F2F),
                            contentPadding: const EdgeInsets.symmetric(horizontal: 8),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                        );
                      }).toList(),
                    ],
                  ),
                ),
                const SizedBox(height: 32),
                // CSV Import/Export block (modernized UI)
                  // Import Wines block
                  Container(
                    decoration: BoxDecoration(
                      color: AppColors.card(context),
                      borderRadius: BorderRadius.circular(22),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.04),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Icon(Icons.upload_file,
                          color: Color(0xFFD32F2F),
                          size: 48),
                        const SizedBox(height: 12),
                        Text(
                          'Import Wines from CSV',
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                color: AppColors.white(context),
                                fontWeight: FontWeight.bold,
                                letterSpacing: 0.2,
                              ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 22),
                        SizedBox(
                          width: 200,
                          height: 46,
                          child: ElevatedButton.icon(
                            onPressed: _isImporting ? null : _importCsv,
                            icon: Icon(Icons.folder_open,
                                color: _isImporting
                                    ? AppColors.white(context).withOpacity(0.7)
                                    : Colors.white,
                                size: 22),
                            label: Text(
                              _isImporting ? 'Importing...' : 'Choose CSV File',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFD32F2F), // red 700
                              disabledBackgroundColor: AppColors.inputFill(context),
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                          ),
                        ),
                        if (_csvImportStatus != null) ...[
                          const SizedBox(height: 18),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            decoration: BoxDecoration(
                              color: _csvImportStatus!.contains('Success')
                                  ? Colors.green.withOpacity(0.13)
                                  : Colors.red.withOpacity(0.13),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  _csvImportStatus!.contains('Success')
                                      ? Icons.check_circle_outline
                                      : Icons.error_outline,
                                  color: _csvImportStatus!.contains('Success')
                                      ? Colors.green
                                      : Colors.red,
                                  size: 20,
                                ),
                                const SizedBox(width: 8),
                                Flexible(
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
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  // Export Wines block
                  Container(
                    decoration: BoxDecoration(
                      color: AppColors.card(context),
                      borderRadius: BorderRadius.circular(22),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.04),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Icon(Icons.download,
                          color: Color(0xFFD32F2F),
                          size: 48),
                        const SizedBox(height: 12),
                        Text(
                          'Export Wine List as CSV',
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                color: AppColors.white(context),
                                fontWeight: FontWeight.bold,
                                letterSpacing: 0.2,
                              ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 22),
                        SizedBox(
                          width: 200,
                          height: 46,
                          child: ElevatedButton.icon(
                            onPressed: () => _exportWineListAsCsv(context),
                            icon: Icon(Icons.share, color: Colors.white, size: 22),
                            label: Text(
                              'Export CSV',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFD32F2F),
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                          ),
                        ),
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

  // ...existing code...

}

