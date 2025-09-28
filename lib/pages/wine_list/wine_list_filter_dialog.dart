import 'package:flutter/material.dart';
import 'package:multi_select_flutter/multi_select_flutter.dart';
import '../../core/constants/color_constants.dart';

class WineListFilterDialog extends StatelessWidget {
  final List<String> selectedKind;
  final List<String> selectedType;
  final List<String> selectedStorage;
  final double? minPrice;
  final double? maxPrice;
  final String? sortCategory;
  final String? sortDirection;
  final ValueChanged<List<String>> onKindChanged;
  final ValueChanged<List<String>> onTypeChanged;
  final ValueChanged<List<String>> onStorageChanged;
  final ValueChanged<double?> onMinPriceChanged;
  final ValueChanged<double?> onMaxPriceChanged;
  final ValueChanged<String?> onSortCategoryChanged;
  final ValueChanged<String?> onSortDirectionChanged;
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
    required this.onKindChanged,
    required this.onTypeChanged,
    required this.onStorageChanged,
    required this.onMinPriceChanged,
    required this.onMaxPriceChanged,
    required this.onSortCategoryChanged,
    required this.onSortDirectionChanged,
    required this.onClearAll,
  }) : super(key: key);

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
                selectedKind.isEmpty ? 'Select Kind' : selectedKind.join(', '),
                style: TextStyle(color: AppColors.white(context), fontWeight: FontWeight.w600, fontSize: 16),
              ),
              initialValue: selectedKind,
              onConfirm: onKindChanged,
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
                selectedType.isEmpty ? 'Select Type' : selectedType.join(', '),
                style: TextStyle(color: AppColors.white(context), fontWeight: FontWeight.w600, fontSize: 16),
              ),
              initialValue: selectedType,
              onConfirm: onTypeChanged,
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
                selectedStorage.isEmpty ? 'Select Storage' : selectedStorage.join(', '),
                style: TextStyle(color: AppColors.white(context), fontWeight: FontWeight.w600, fontSize: 16),
              ),
              initialValue: selectedStorage,
              onConfirm: onStorageChanged,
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
                    sortCategory,
                    onSortCategoryChanged,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _styledDropdown(
                    context,
                    'Direction',
                    ['Ascending', 'Descending'],
                    sortDirection,
                    onSortDirectionChanged,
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
                    initialValue: minPrice?.toString() ?? '',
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
                    onChanged: (value) => onMinPriceChanged(double.tryParse(value)),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    initialValue: maxPrice?.toString() ?? '',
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
                    onChanged: (value) => onMaxPriceChanged(double.tryParse(value)),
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
                onPressed: onClearAll,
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
