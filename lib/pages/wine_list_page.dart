import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import '../db/wine_database.dart';
import 'wine_detail_page.dart';
import 'add_wine_page.dart';
import 'wine_card.dart';

import '../constants.dart';

class WineListPage extends StatefulWidget {
  final int userId;
  const WineListPage({super.key, required this.userId});

  @override
  State<WineListPage> createState() => _WineListPageState();
}

class _WineListPageState extends State<WineListPage> {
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
  String? _selectedKind;
  String? _selectedType;
  String? _selectedStorage;
  double? _minPrice, _maxPrice;
  String? _sortCategory, _sortDirection;

  @override
  void initState() {
    super.initState();
    // Set navigation bar color to match app background
    SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle(
      systemNavigationBarColor: kBackgroundColor,
      systemNavigationBarIconBrightness: Brightness.light,
    ));
    _loadWines();
  }

  Future<void> _loadWines() async {
    try {
      final wines = await WineDatabase.getWines(widget.userId);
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
        userId: wine.userId,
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
      await _loadWines();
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
    if (_selectedKind != null) {
      filteredWines = filteredWines.where((wine) => wine.kind == _selectedKind).toList();
    }
    if (_selectedType != null) {
      filteredWines = filteredWines.where((wine) => wine.type == _selectedType).toList();
    }
    if (_selectedStorage != null) {
      filteredWines = filteredWines.where((wine) => wine.storage == _selectedStorage).toList();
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
      backgroundColor: kBackgroundColor,
      body: Column(
        children: [
          Padding(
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
                              hintText: 'Search...',
                              prefixIcon: const Icon(Icons.search, color: kWhite70),
                              filled: true,
                              fillColor: kInputFillColor,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(20),
                                borderSide: const BorderSide(color: kBorderColor, width: 1),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(20),
                                borderSide: const BorderSide(color: kBorderColor, width: 1),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(20),
                                borderSide: const BorderSide(color: kFocusedBorderColor, width: 1.5),
                              ),
                              hintStyle: const TextStyle(color: kWhite70),
                            ),
                            style: const TextStyle(color: kWhite),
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
                          child: IconButton(
                            icon: const Icon(Icons.filter_list, color: kWhite70),
                            tooltip: 'Filter',
                            onPressed: () => _showFilterDialog(context),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          SizedBox(height: 4),
          Expanded(
            child: ListView.builder(
              padding: EdgeInsets.only(top: 0),
              itemCount: filteredWines.length,
              itemBuilder: (context, index) {
                final wine = filteredWines[index];
                Color iconColor;
                switch (wine.kind.toLowerCase()) {
                  case 'white':
                    iconColor = kWhite;
                    break;
                  case 'rose':
                  case 'rosé':
                    iconColor = kPinkAccent;
                    break;
                  case 'red':
                  default:
                    iconColor = kRedAccent;
                }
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
                          backgroundColor: kInputFillColor,
                          foregroundColor: kWhite,
                          icon: Icons.share,
                          label: 'Share',
                          borderRadius: BorderRadius.circular(16),
                        ),
                        SlidableAction(
                          onPressed: (context) async {
                            final confirm = await showDialog<bool>(
                              context: context,
                              builder: (context) => AlertDialog(
                                backgroundColor: kDialogColor,
                                title: const Text('Delete Wine', style: TextStyle(color: kWhite)),
                                content: Text('Are you sure you want to delete "${wine.name}"?', style: const TextStyle(color: kWhite70)),
                                actions: [
                                  TextButton(
                                    child: const Text('Cancel', style: TextStyle(color: kWhite70)),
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
                                await _loadWines();
                              } catch (e) {
                                _showError('Failed to delete wine.');
                              }
                            }
                          },
                          backgroundColor: kRedAccent,
                          foregroundColor: kWhite,
                          icon: Icons.delete,
                          label: 'Delete',
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ],
                    ),
                    child: WineCard(
                      wine: wine,
                      iconColor: iconColor,
                      onDecrement: () {
                        _updateWineAmount(wine, wine.amount - 1);
                      },
                      onIncrement: () {
                        _updateWineAmount(wine, wine.amount + 1);
                      },
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => AddWinePage(
                userId: widget.userId,
                onWineAdded: _loadWines,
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
  final kinds = ['Red', 'White', 'Rosé'];
  final types = ['Standard', 'Dessert', 'Sparkling'];
  final storages = ['Standard', 'Preserve', 'Archive'];

    showModalBottomSheet(
      context: context,
      backgroundColor: kDialogColor,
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
                    const Text('Filter & Sort Wines', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: kWhite)),
                    IconButton(
                      icon: const Icon(Icons.close, color: kWhite),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                _styledDropdown('Kind', kinds, _selectedKind, (val) => setState(() => _selectedKind = val)),
                _styledDropdown('Type', types, _selectedType, (val) => setState(() => _selectedType = val)),
                _styledDropdown('Storage', storages, _selectedStorage, (val) => setState(() => _selectedStorage = val)),
                const SizedBox(height: 16),
                const Text('Sort by', style: TextStyle(color: kWhite70)),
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
                const Text('Price Range', style: TextStyle(color: kWhite70)),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        initialValue: _minPrice?.toString() ?? '',
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: 'Min',
                          labelStyle: const TextStyle(color: kWhite70),
                          filled: true,
                          fillColor: kInputFillColor,
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(color: kBorderColor, width: 1),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(color: kRedAccent, width: 2),
                          ),
                        ),
                        style: const TextStyle(color: kWhite),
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
                          labelStyle: const TextStyle(color: kWhite70),
                          filled: true,
                          fillColor: kInputFillColor,
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(color: kBorderColor, width: 1),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(color: kRedAccent, width: 2),
                          ),
                        ),
                        style: const TextStyle(color: kWhite),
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
                      foregroundColor: kWhite,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      textStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                    onPressed: () {
                      setState(() {
                        _selectedKind = null;
                        _selectedType = null;
                        _selectedStorage = null;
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

  Widget _styledDropdown(String label, List<String> items, String? selected, ValueChanged<String?> onChanged) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Theme(
        data: Theme.of(context).copyWith(
          canvasColor: kDialogColor,
          dialogBackgroundColor: kDialogColor,
          splashColor: kRedAccent.withOpacity(0.2),
          highlightColor: kRedAccent.withOpacity(0.1),
          popupMenuTheme: const PopupMenuThemeData(
            color: kDialogColor,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.all(Radius.circular(16)),
            ),
          ),
        ),
        child: DropdownButtonFormField<String?>(
          value: selected,
          isExpanded: true,
          decoration: InputDecoration(
            labelText: label,
            labelStyle: const TextStyle(color: kWhite70, fontWeight: FontWeight.bold),
            filled: true,
            fillColor: kInputFillColor,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: kFocusedBorderColor),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: kBorderColor),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: kRedAccent, width: 2),
            ),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          ),
          dropdownColor: kDialogColor,
          style: const TextStyle(color: kWhite, fontWeight: FontWeight.w600),
          icon: const Icon(Icons.arrow_drop_down, color: kWhite70),
          items: [
            const DropdownMenuItem<String?>(
              value: null,
              child: Text('Any', style: TextStyle(color: kWhite54, fontStyle: FontStyle.italic)),
            ),
            ...items.map((item) => DropdownMenuItem<String?>(
                  value: item,
                  child: Text(item, style: const TextStyle(color: kWhite)),
                )),
          ],
          onChanged: onChanged,
        ),
      ),
    );
  }
}
