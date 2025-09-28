import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import '../data/db/wine_database.dart';
import 'wine_detail_page.dart';
import 'add_wine_page.dart';
import 'wine_list/wine_card.dart';
import 'wine_list/wine_list_search_bar.dart';
import 'wine_list/wine_list_empty_state.dart';
import 'wine_list/wine_list_bottom_space.dart';
import 'wine_list/wine_list_view.dart';

import '../core/constants/color_constants.dart';
// Removed unused import
import 'wine_list/wine_list_filter_dialog.dart';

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
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.only(
              left: 0,
              top: MediaQuery.of(context).padding.top + 20,
              right: 16,
            ),
            child: WineListSearchBar(
              searchQuery: _searchQuery,
              onSearchChanged: (value) => setState(() => _searchQuery = value),
              onFilterPressed: () => _showFilterDialog(context),
              isFilterActive: _isFilterActive,
            ),
          ),
          const SizedBox(height: 4),
          Expanded(
            child: filteredWines.isEmpty
              ? const WineListEmptyState()
              : WineListView(
                  wines: filteredWines,
                  onUpdateAmount: (wine, newAmount) => _updateWineAmount(wine, newAmount),
                  loadWines: loadWines,
                ),
          ),
          const WineListBottomSpace(),
        ],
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
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.dialog(context),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      isScrollControlled: true,
      builder: (context) {
        return WineListFilterDialog(
          selectedKind: _selectedKind,
          selectedType: _selectedType,
          selectedStorage: _selectedStorage,
          minPrice: _minPrice,
          maxPrice: _maxPrice,
          sortCategory: _sortCategory,
          sortDirection: _sortDirection,
          onKindChanged: (values) => setState(() => _selectedKind = List<String>.from(values)),
          onTypeChanged: (values) => setState(() => _selectedType = List<String>.from(values)),
          onStorageChanged: (values) => setState(() => _selectedStorage = List<String>.from(values)),
          onMinPriceChanged: (value) => setState(() => _minPrice = value),
          onMaxPriceChanged: (value) => setState(() => _maxPrice = value),
          onSortCategoryChanged: (value) => setState(() => _sortCategory = value),
          onSortDirectionChanged: (value) => setState(() => _sortDirection = value),
          onClearAll: () {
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
        );
      },
    );
  }

  // _styledDropdown is still used for sort and direction, so keep it for those fields only.
  // The kind, type, and storage filters now use MultiSelectDialogField above.
// Removed unused _styledDropdown method
}
