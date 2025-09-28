import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import '../data/db/wine_database.dart';
import 'wine_detail_page.dart';
import 'add_wine_page.dart';
import 'wine_list/wine_card.dart';

import '../core/constants/color_constants.dart';
import 'package:multi_select_flutter/multi_select_flutter.dart';

class WineListPage extends StatefulWidget {
  const WineListPage({super.key});

  @override
  @override
  WineListPageState createState() => WineListPageState();
}

class WineListPageState extends State<WineListPage> {
  bool get _isFilterActive {
    return _selectedKind.isNotEmpty ||
        _selectedType.isNotEmpty ||
        _selectedStorage.isNotEmpty ||
        _minPrice != null ||
        _maxPrice != null ||
        _sortCategory != null ||
        _sortDirection != null;
  }
  void _showError(String message, [Object? error]) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
    }
    if (error != null) {
      // ignore: avoid_print
      print('Error: $message\n$error');
    }
  }

  List<Wine> _wines = [];
  String _searchQuery = '';
  // Filter state
  List<String> _selectedKind = [];
  List<String> _selectedType = [];
  List<String> _selectedStorage = [];
  double? _minPrice, _maxPrice;
  String? _sortCategory, _sortDirection;

  @override
  void initState() {
    super.initState();
  loadWines();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Set navigation bar color to match app background (safe to use context here)
    SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle(
      systemNavigationBarColor: AppColors.background(context),
      systemNavigationBarIconBrightness: Brightness.light,
    ));
  }

  Future<void> loadWines() async {
    try {
  final wines = await WineDatabase.getWines();
      setState(() {
        _wines = wines;
      });
    } catch (e) {
      _showError('Failed to load wines.', e);
    }
  }

  Future<void> _updateWineAmount(Wine wine, int newAmount) async {
    if (wine.amount == newAmount) return;
    try {
      final updatedWine = Wine(
        id: wine.id,
        name: wine.name,
        year: wine.year,
        price: wine.price,
        kind: wine.kind,
        type: wine.type,
        winery: wine.winery,
        grape: wine.grape,
        region: wine.region,
        country: wine.country,
        storage: wine.storage,
        amount: newAmount,
        comment: wine.comment,
        imageFront: wine.imageFront,
        imageBack: wine.imageBack,
      );
      await WineDatabase.updateWineAmount(updatedWine);
  await loadWines();
    } catch (e) {
      _showError('Failed to update wine amount.', e);
    }
  }

  @override
  Widget build(BuildContext context) {
    List<Wine> filteredWines = _wines;
    if (_searchQuery.isNotEmpty) {
      final query = _searchQuery.toLowerCase();
      filteredWines = filteredWines.where((wine) =>
        wine.name.toLowerCase().contains(query) ||
        wine.winery.toLowerCase().contains(query) ||
        wine.grape.toLowerCase().contains(query) ||
        wine.region.toLowerCase().contains(query) ||
        wine.country.toLowerCase().contains(query)
      ).toList();
    }
    if (_selectedKind.isNotEmpty) {
      String normalizeKind(String kind) {
        // Remove accents and lowercase
        return kind
          .toLowerCase()
          .replaceAll('é', 'e')
          .replaceAll('è', 'e')
          .replaceAll('ê', 'e')
          .replaceAll('ë', 'e');
      }
      final selectedKindNorms = _selectedKind.map(normalizeKind).toSet();
      filteredWines = filteredWines.where((wine) => selectedKindNorms.contains(normalizeKind(wine.kind))).toList();
    }
    if (_selectedType.isNotEmpty) {
      filteredWines = filteredWines.where((wine) => _selectedType.contains(wine.type)).toList();
    }
    if (_selectedStorage.isNotEmpty) {
      filteredWines = filteredWines.where((wine) => _selectedStorage.contains(wine.storage)).toList();
    }
    if (_minPrice != null) {
      filteredWines = filteredWines.where((wine) => wine.price >= _minPrice!).toList();
    }
    if (_maxPrice != null) {
      filteredWines = filteredWines.where((wine) => wine.price <= _maxPrice!).toList();
    }
    // Sorting
    if (_sortCategory != null && _sortDirection != null) {
      filteredWines.sort((a, b) {
        int cmp;
        switch (_sortCategory) {
          case 'Name':
            cmp = a.name.toLowerCase().compareTo(b.name.toLowerCase());
            break;
          case 'Year':
            cmp = a.year.compareTo(b.year);
            break;
          case 'Kind':
            cmp = a.kind.toLowerCase().compareTo(b.kind.toLowerCase());
            break;
          case 'Type':
            cmp = a.type.toLowerCase().compareTo(b.type.toLowerCase());
            break;
          case 'Grape':
            cmp = a.grape.toLowerCase().compareTo(b.grape.toLowerCase());
            break;
          case 'Winery':
            cmp = a.winery.toLowerCase().compareTo(b.winery.toLowerCase());
            break;
          case 'Region':
            cmp = a.region.toLowerCase().compareTo(b.region.toLowerCase());
            break;
          case 'Country':
            cmp = a.country.toLowerCase().compareTo(b.country.toLowerCase());
            break;
          case 'Storage':
            cmp = a.storage.toLowerCase().compareTo(b.storage.toLowerCase());
            break;
          case 'Price':
            cmp = a.price.compareTo(b.price);
            break;
          default:
            cmp = 0;
        }
        return _sortDirection == 'Ascending' ? cmp : -cmp;
      });
    }

    return Scaffold(
      backgroundColor: AppColors.background(context),
      body: filteredWines.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32.0),
                child: Text(
                  'Press on the Add Wine button on the bottom right to add your first wine to your list!',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.white70(context),
                  ),
                ),
              ),
            )
          : ListView.builder(
              padding: EdgeInsets.only(top: 0),
              itemCount: filteredWines.length + 3, // +1 for search/filter, +1 for spacing, +1 for bottom space
              itemBuilder: (context, index) {
                if (index == 0) {
                  // Search bar and filter button
                  return Padding(
                    padding: EdgeInsets.only(
                      left: 0,
                      top: MediaQuery.of(context).padding.top + 20,
                      right: 16,
                    ),
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        double maxWidth = 500;
                        double width = constraints.maxWidth < maxWidth ? constraints.maxWidth : maxWidth;
                        return Center(
                          child: SizedBox(
                            width: width,
                            child: Row(
                              children: [
                                const SizedBox(width: 20),
                                Expanded(
                                  child: TextField(
                                    decoration: InputDecoration(
                                      hintText: 'Search anything...',
                                      prefixIcon: Icon(Icons.search, color: AppColors.white70(context)),
                                      filled: true,
                                      fillColor: AppColors.inputFill(context),
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(20),
                                        borderSide: BorderSide(color: AppColors.border(context), width: 1),
                                      ),
                                      enabledBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(20),
                                        borderSide: BorderSide(color: AppColors.border(context), width: 1),
                                      ),
                                      focusedBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(20),
                                        borderSide: BorderSide(color: AppColors.focusedBorder(context), width: 1.5),
                                      ),
                                      hintStyle: TextStyle(color: AppColors.white70(context)),
                                    ),
                                    style: TextStyle(color: AppColors.white(context)),
                                    onChanged: (value) {
                                      setState(() {
                                        _searchQuery = value;
                                      });
                                    },
                                  ),
                                ),
                                const SizedBox(width: 8),
                                const SizedBox(width: 8),
                                Material(
                                  color: Colors.transparent,
                                  child: Stack(
                                    children: [
                                      IconButton(
                                        icon: Icon(Icons.filter_list, color: AppColors.white70(context)),
                                        tooltip: 'Filter',
                                        onPressed: () => _showFilterDialog(context),
                                      ),
                                      if (_isFilterActive)
                                        Positioned(
                                          right: 8,
                                          top: 8,
                                          child: Container(
                                            width: 10,
                                            height: 10,
                                            decoration: BoxDecoration(
                                              color: Colors.red,
                                              shape: BoxShape.circle,
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  );
                } else if (index == 1) {
                  return const SizedBox(height: 4);
                } else if (index == filteredWines.length + 2) {
                  // Extra space at the bottom
                  return const SizedBox(height: 80);
                } else {
                  final wine = filteredWines[index - 2];
                  // Icon color is now handled inside WineCard
                  return Container(
                    margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                    child: Slidable(
                      key: ValueKey(wine.id),
                      endActionPane: ActionPane(
                        motion: const DrawerMotion(),
                        extentRatio: 0.45,
                        children: [
                          SlidableAction(
                            onPressed: (context) async {
                              final shareText = '${wine.name} (${wine.year})\n${wine.kind} - ${wine.type}\n${wine.winery}, ${wine.region}, ${wine.country}';
                              await Share.share(shareText);
                            },
                            backgroundColor: AppColors.inputFill(context),
                            foregroundColor: AppColors.white(context),
                            icon: Icons.share,
                            label: 'Share',
                            borderRadius: BorderRadius.circular(16),
                          ),
                          SlidableAction(
                            onPressed: (context) async {
                              final confirm = await showDialog<bool>(
                                context: context,
                                builder: (context) => AlertDialog(
                                  backgroundColor: AppColors.dialog(context),
                                  title: Text('Delete Wine', style: TextStyle(color: AppColors.white(context))),
                                  content: Text('Are you sure you want to delete "${wine.name}"?', style: TextStyle(color: AppColors.white70(context))),
                                  actions: [
                                    TextButton(
                                      child: Text('Cancel', style: TextStyle(color: AppColors.white70(context))),
                                      onPressed: () => Navigator.of(context).pop(false),
                                    ),
                                    TextButton(
                                      child: const Text('Delete', style: TextStyle(color: kRedAccent)),
                                      onPressed: () => Navigator.of(context).pop(true),
                                    ),
                                  ],
                                ),
                              );
                              if (confirm == true && wine.id != null) {
                                try {
                                  await WineDatabase.deleteWine(wine.id!);
                                  await loadWines();
                                } catch (e) {
                                  _showError('Failed to delete wine.');
                                }
                              }
                            },
                            backgroundColor: kRedAccent,
                            foregroundColor: AppColors.white(context),
                            icon: Icons.delete,
                            label: 'Delete',
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ],
                      ),
                      child: WineCard(
                        wine: wine,
                        onDecrement: () {
                          _updateWineAmount(wine, wine.amount - 1);
                        },
                        onIncrement: () {
                          _updateWineAmount(wine, wine.amount + 1);
                        },
                        onTap: () async {
                          await Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (context) => WineDetailPage(wine: wine),
                            ),
                          );
                          await loadWines();
                        },
                      ),
                    ),
                  );
                }
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => AddWinePage(
                onWineAdded: loadWines,
              ),
            ),
          );
        },
        tooltip: 'Add Wine',
        child: const Icon(Icons.add),
      ),
    );
  }

  void _showFilterDialog(BuildContext context) {
  final kinds = ['Red', 'White', 'Rose'];
  final types = ['Standard', 'Dessert', 'Sparkling'];
  final storages = ['Standard', 'Preserve', 'Archive'];

    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.dialog(context),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      isScrollControlled: true,
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            left: 24,
            right: 24,
            top: 8,
            bottom: MediaQuery.of(context).viewInsets.bottom + 120,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Filter & Sort Wines', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.white(context))),
                    IconButton(
                      icon: Icon(Icons.close, color: AppColors.white(context)),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                MultiSelectDialogField<String>(
                  items: [
                    MultiSelectItem<String>('Red', 'Red'),
                    MultiSelectItem<String>('White', 'White'),
                    MultiSelectItem<String>('Rose', 'Rose'),
                    ...kinds.where((k) => k != 'Red' && k != 'White' && k != 'Rose' && k != 'Rosé').map((e) => MultiSelectItem<String>(e == 'Rosé' ? 'Rose' : e, e == 'Rosé' ? 'Rose' : e)),
                  ],
                  title: Text('Kind', style: TextStyle(color: AppColors.white(context), fontWeight: FontWeight.bold)),
                  selectedColor: kRedAccent,
                  decoration: BoxDecoration(
                    color: AppColors.inputFill(context),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.border(context), width: 1),
                  ),
                  buttonIcon: Icon(Icons.wine_bar, color: AppColors.white70(context)),
                  buttonText: Text(
                    _selectedKind.isEmpty ? 'Select Kind' : _selectedKind.join(', '),
                    style: TextStyle(color: AppColors.white(context), fontWeight: FontWeight.w600, fontSize: 16),
                  ),
                  initialValue: _selectedKind,
                  onConfirm: (values) => setState(() => _selectedKind = List<String>.from(values)),
                  chipDisplay: MultiSelectChipDisplay.none(),
                  dialogWidth: MediaQuery.of(context).size.width * 0.85,
                  dialogHeight: 300,
                  barrierColor: Colors.black54,
                  // separateSelectedItems removed to keep order fixed
                  backgroundColor: AppColors.dialog(context),
                  itemsTextStyle: TextStyle(
                    color: AppColors.white(context),
                  ),
                  checkColor: AppColors.white(context),
                  selectedItemsTextStyle: TextStyle(
                    color: kRedAccent,
                    fontWeight: FontWeight.bold,
                  ),
                  // Customization for checkbox and selected item appearance
                  // dialogListType and selectedItemBuilder not supported, removed. Popup will use improved color and text styling above.
                ),
                SizedBox(height: 8),
                MultiSelectDialogField<String>(
                  items: [
                    MultiSelectItem<String>('Standard', 'Standard'),
                    MultiSelectItem<String>('Dessert', 'Dessert'),
                    MultiSelectItem<String>('Sparkling', 'Sparkling'),
                  ],
                  title: Text('Type', style: TextStyle(color: AppColors.white(context), fontWeight: FontWeight.bold)),
                  selectedColor: kRedAccent,
                  decoration: BoxDecoration(
                    color: AppColors.inputFill(context),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.border(context), width: 1),
                  ),
                  buttonIcon: Icon(Icons.category, color: AppColors.white70(context)),
                  buttonText: Text(
                    _selectedType.isEmpty ? 'Select Type' : _selectedType.join(', '),
                    style: TextStyle(color: AppColors.white(context), fontWeight: FontWeight.w600, fontSize: 16),
                  ),
                  initialValue: _selectedType,
                  onConfirm: (values) => setState(() => _selectedType = List<String>.from(values)),
                  chipDisplay: MultiSelectChipDisplay.none(),
                  dialogWidth: MediaQuery.of(context).size.width * 0.85,
                  dialogHeight: 200,
                  barrierColor: Colors.black54,
                  // separateSelectedItems removed to keep order fixed
                  backgroundColor: AppColors.dialog(context),
                  itemsTextStyle: TextStyle(
                    color: AppColors.white(context),
                  ),
                  selectedItemsTextStyle: TextStyle(
                    color: kRedAccent,
                    fontWeight: FontWeight.bold,
                  ),
                  checkColor: AppColors.white(context),
                ),
                SizedBox(height: 8),
                MultiSelectDialogField<String>(
                  items: [
                    MultiSelectItem<String>('Standard', 'Standard'),
                    MultiSelectItem<String>('Preserve', 'Preserve'),
                    MultiSelectItem<String>('Archive', 'Archive'),
                  ],
                  title: Text('Storage', style: TextStyle(color: AppColors.white(context), fontWeight: FontWeight.bold)),
                  selectedColor: kRedAccent,
                  decoration: BoxDecoration(
                    color: AppColors.inputFill(context),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.border(context), width: 1),
                  ),
                  buttonIcon: Icon(Icons.store, color: AppColors.white70(context)),
                  buttonText: Text(
                    _selectedStorage.isEmpty ? 'Select Storage' : _selectedStorage.join(', '),
                    style: TextStyle(color: AppColors.white(context), fontWeight: FontWeight.w600, fontSize: 16),
                  ),
                  initialValue: _selectedStorage,
                  onConfirm: (values) => setState(() => _selectedStorage = List<String>.from(values)),
                  chipDisplay: MultiSelectChipDisplay.none(),
                  dialogWidth: MediaQuery.of(context).size.width * 0.85,
                  dialogHeight: 200,
                  barrierColor: Colors.black54,
                  // separateSelectedItems removed to keep order fixed
                  backgroundColor: AppColors.dialog(context),
                  itemsTextStyle: TextStyle(
                    color: AppColors.white(context),
                  ),
                  selectedItemsTextStyle: TextStyle(
                    color: kRedAccent,
                    fontWeight: FontWeight.bold,
                  ),
                  checkColor: AppColors.white(context),
                ),
                SizedBox(height: 8),
                const SizedBox(height: 16),
                Text('Sort by', style: TextStyle(color: AppColors.white70(context))),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: _styledDropdown(
                        'Category',
                        [
                          'Name', 'Year', 'Kind', 'Type', 'Grape', 'Winery', 'Region', 'Country', 'Storage', 'Price'
                        ],
                        _sortCategory,
                        (value) => setState(() => _sortCategory = value),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _styledDropdown(
                        'Direction',
                        ['Ascending', 'Descending'],
                        _sortDirection,
                        (value) => setState(() => _sortDirection = value),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text('Price Range', style: TextStyle(color: AppColors.white70(context))),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        initialValue: _minPrice?.toString() ?? '',
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: 'Min',
                          labelStyle: TextStyle(color: AppColors.white70(context)),
                          filled: true,
                          fillColor: AppColors.inputFill(context),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(color: AppColors.border(context), width: 1),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(color: kRedAccent, width: 2),
                          ),
                        ),
                        style: TextStyle(color: AppColors.white(context)),
                        onChanged: (value) {
                          setState(() => _minPrice = double.tryParse(value));
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        initialValue: _maxPrice?.toString() ?? '',
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: 'Max',
                          labelStyle: TextStyle(color: AppColors.white70(context)),
                          filled: true,
                          fillColor: AppColors.inputFill(context),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(color: AppColors.border(context), width: 1),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(color: kRedAccent, width: 2),
                          ),
                        ),
                        style: TextStyle(color: AppColors.white(context)),
                        onChanged: (value) {
                          setState(() => _maxPrice = double.tryParse(value));
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: TextButton(
                    style: TextButton.styleFrom(
                      backgroundColor: kRedAccent,
                      foregroundColor: AppColors.white(context),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      textStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                    onPressed: () {
                      setState(() {
                        _selectedKind = [];
                        _selectedType = [];
                        _selectedStorage = [];
                        _minPrice = null;
                        _maxPrice = null;
                        _sortCategory = null;
                        _sortDirection = null;
                        _searchQuery = '';
                      });
                      Navigator.of(context).pop();
                    },
                    child: const Text('Clear All'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // _styledDropdown is still used for sort and direction, so keep it for those fields only.
  // The kind, type, and storage filters now use MultiSelectDialogField above.
  Widget _styledDropdown(String label, List<String> items, String? selected, ValueChanged<String?> onChanged) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Theme(
        data: Theme.of(context).copyWith(
          canvasColor: AppColors.dialog(context),
          splashColor: kRedAccent.withOpacity(0.2),
          highlightColor: kRedAccent.withOpacity(0.1),
          popupMenuTheme: PopupMenuThemeData(
            color: AppColors.dialog(context),
            shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.all(Radius.circular(16)),
            ),
          ), dialogTheme: DialogThemeData(backgroundColor: AppColors.dialog(context)),
        ),
        child: DropdownButtonFormField<String?>(
          value: selected,
          isExpanded: true,
          decoration: InputDecoration(
            labelText: label,
            labelStyle: TextStyle(color: AppColors.white70(context), fontWeight: FontWeight.bold),
            filled: true,
            fillColor: AppColors.inputFill(context),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide(color: AppColors.focusedBorder(context)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide(color: AppColors.border(context)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: kRedAccent, width: 2),
            ),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          ),
          dropdownColor: AppColors.dialog(context),
          style: TextStyle(color: AppColors.white(context), fontWeight: FontWeight.w600),
          icon: Icon(Icons.arrow_drop_down, color: AppColors.white70(context)),
          items: [
            DropdownMenuItem<String?>(
              value: null,
              child: Text('Any', style: TextStyle(color: AppColors.white54(context), fontStyle: FontStyle.italic)),
            ),
            ...items.map((item) => DropdownMenuItem<String?>(
                  value: item,
                  child: Text(item, style: TextStyle(color: AppColors.white(context))),
                )),
          ],
          onChanged: onChanged,
        ),
      ),
    );
  }
}
