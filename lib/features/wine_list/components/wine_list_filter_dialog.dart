import 'package:flutter/material.dart';
import 'package:multi_select_flutter/multi_select_flutter.dart';
import 'package:joostwineappv3/core/constants/color_constants.dart';
import 'package:go_router/go_router.dart';

class WineListFilterDialog extends StatefulWidget {
  final List<String> selectedKind;
  final List<String> selectedType;
  final List<String> selectedStorage;
  final double? minPrice;
  final double? maxPrice;
  final String? sortCategory;
  final String? sortDirection;
  final String? shelfLifeStart;
  final String? shelfLifeEnd;
  final ValueChanged<List<String>> onKindChanged;
  final ValueChanged<List<String>> onTypeChanged;
  final ValueChanged<List<String>> onStorageChanged;
  final ValueChanged<double?> onMinPriceChanged;
  final ValueChanged<double?> onMaxPriceChanged;
  final ValueChanged<String?> onSortCategoryChanged;
  final ValueChanged<String?> onSortDirectionChanged;
  final ValueChanged<String?> onShelfLifeStartChanged;
  final ValueChanged<String?> onShelfLifeEndChanged;
  final VoidCallback onClearAll;

  const WineListFilterDialog({
    Key? key,
    required this.selectedKind,
    required this.selectedType,
    required this.selectedStorage,
    required this.minPrice,
    required this.maxPrice,
    required this.sortCategory,
    required this.sortDirection,
    required this.shelfLifeStart,
    required this.shelfLifeEnd,
    required this.onKindChanged,
    required this.onTypeChanged,
    required this.onStorageChanged,
    required this.onMinPriceChanged,
    required this.onMaxPriceChanged,
    required this.onSortCategoryChanged,
    required this.onSortDirectionChanged,
    required this.onShelfLifeStartChanged,
    required this.onShelfLifeEndChanged,
    required this.onClearAll,
  }) : super(key: key);

  @override
  State<WineListFilterDialog> createState() => _WineListFilterDialogState();
}

class _WineListFilterDialogState extends State<WineListFilterDialog> {
  late List<String> kind;
  late List<String> type;
  late List<String> storage;
  late String? shelfLifeStart;
  late String? shelfLifeEnd;

  @override
  void initState() {
    super.initState();
    kind = List<String>.from(widget.selectedKind);
    type = List<String>.from(widget.selectedType);
    storage = List<String>.from(widget.selectedStorage);
    shelfLifeStart = widget.shelfLifeStart;
    shelfLifeEnd = widget.shelfLifeEnd;
  }

  @override
  Widget build(BuildContext context) {
  final kinds = ['Red', 'White', 'Rose'];
  final types = ['Standard', 'Dessert', 'Sparkling'];
  final storages = ['Standard', 'Preserve', 'Archive'];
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
              items: kinds.map((k) => MultiSelectItem<String>(k, k)).toList(),
              title: Text('Kind', style: TextStyle(color: AppColors.white(context), fontWeight: FontWeight.bold)),
              selectedColor: kRedAccent,
              decoration: BoxDecoration(
                color: AppColors.inputFill(context),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.border(context), width: 1),
              ),
              buttonIcon: Icon(Icons.wine_bar, color: AppColors.white70(context)),
              buttonText: Text(
                kind.isEmpty ? 'Select Kind' : kind.join(', '),
                style: TextStyle(color: AppColors.white(context), fontWeight: FontWeight.w600, fontSize: 16),
              ),
              initialValue: kind,
              onConfirm: (values) {
                setState(() => kind = List<String>.from(values));
                widget.onKindChanged(values);
              },
              chipDisplay: MultiSelectChipDisplay.none(),
              dialogWidth: MediaQuery.of(context).size.width * 0.85,
              dialogHeight: 300,
              barrierColor: Colors.black54,
              backgroundColor: AppColors.dialog(context),
              itemsTextStyle: TextStyle(color: AppColors.white(context)),
              checkColor: AppColors.white(context),
              selectedItemsTextStyle: TextStyle(color: kRedAccent, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 8),
            MultiSelectDialogField<String>(
              items: types.map((t) => MultiSelectItem<String>(t, t)).toList(),
              title: Text('Type', style: TextStyle(color: AppColors.white(context), fontWeight: FontWeight.bold)),
              selectedColor: kRedAccent,
              decoration: BoxDecoration(
                color: AppColors.inputFill(context),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.border(context), width: 1),
              ),
              buttonIcon: Icon(Icons.category, color: AppColors.white70(context)),
              buttonText: Text(
                type.isEmpty ? 'Select Type' : type.join(', '),
                style: TextStyle(color: AppColors.white(context), fontWeight: FontWeight.w600, fontSize: 16),
              ),
              initialValue: type,
              onConfirm: (values) {
                setState(() => type = List<String>.from(values));
                widget.onTypeChanged(values);
              },
              chipDisplay: MultiSelectChipDisplay.none(),
              dialogWidth: MediaQuery.of(context).size.width * 0.85,
              dialogHeight: 200,
              barrierColor: Colors.black54,
              backgroundColor: AppColors.dialog(context),
              itemsTextStyle: TextStyle(color: AppColors.white(context)),
              selectedItemsTextStyle: TextStyle(color: kRedAccent, fontWeight: FontWeight.bold),
              checkColor: AppColors.white(context),
            ),
            SizedBox(height: 8),
            MultiSelectDialogField<String>(
              items: storages.map((s) => MultiSelectItem<String>(s, s)).toList(),
              title: Text('Storage', style: TextStyle(color: AppColors.white(context), fontWeight: FontWeight.bold)),
              selectedColor: kRedAccent,
              decoration: BoxDecoration(
                color: AppColors.inputFill(context),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.border(context), width: 1),
              ),
              buttonIcon: Icon(Icons.store, color: AppColors.white70(context)),
              buttonText: Text(
                storage.isEmpty ? 'Select Storage' : storage.join(', '),
                style: TextStyle(color: AppColors.white(context), fontWeight: FontWeight.w600, fontSize: 16),
              ),
              initialValue: storage,
              onConfirm: (values) {
                setState(() => storage = List<String>.from(values));
                widget.onStorageChanged(values);
              },
              chipDisplay: MultiSelectChipDisplay.none(),
              dialogWidth: MediaQuery.of(context).size.width * 0.85,
              dialogHeight: 200,
              barrierColor: Colors.black54,
              backgroundColor: AppColors.dialog(context),
              itemsTextStyle: TextStyle(color: AppColors.white(context)),
              selectedItemsTextStyle: TextStyle(color: kRedAccent, fontWeight: FontWeight.bold),
              checkColor: AppColors.white(context),
            ),
            SizedBox(height: 8),
            Text('Shelf Life Start', style: TextStyle(color: AppColors.white70(context))),
            TextFormField(
              initialValue: shelfLifeStart ?? '',
              decoration: InputDecoration(
                labelText: 'Start (YYYY-MM-DD)',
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
                setState(() => shelfLifeStart = value);
                widget.onShelfLifeStartChanged(value);
              },
            ),
            SizedBox(height: 8),
            Text('Shelf Life End', style: TextStyle(color: AppColors.white70(context))),
            TextFormField(
              initialValue: shelfLifeEnd ?? '',
              decoration: InputDecoration(
                labelText: 'End (YYYY-MM-DD)',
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
                setState(() => shelfLifeEnd = value);
                widget.onShelfLifeEndChanged(value);
              },
            ),
            SizedBox(height: 8),
            const SizedBox(height: 16),
            Text('Sort by', style: TextStyle(color: AppColors.white70(context))),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: _styledDropdown(
                    context,
                    'Category',
                    [
                      'Name', 'Year', 'Kind', 'Type', 'Grape', 'Winery', 'Region', 'Country', 'Storage', 'Price'
                    ],
                    widget.sortCategory,
                    widget.onSortCategoryChanged,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _styledDropdown(
                    context,
                    'Direction',
                    ['Ascending', 'Descending'],
                    widget.sortDirection,
                    widget.onSortDirectionChanged,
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
                    initialValue: widget.minPrice?.toString() ?? '',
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
                      widget.onMinPriceChanged(double.tryParse(value));
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    initialValue: widget.maxPrice?.toString() ?? '',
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
                      widget.onMaxPriceChanged(double.tryParse(value));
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
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  textStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.white),
                ),
                onPressed: widget.onClearAll,
                child: const Text('Clear All'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _styledDropdown(BuildContext context, String label, List<String> items, String? selected, ValueChanged<String?> onChanged) {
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
