import 'dart:io';
import 'package:flutter/material.dart';
import '../../core/constants/color_constants.dart';
import '../../core/constants/wine_presets.dart';
import 'wine_image_picker.dart';

class WineForm extends StatelessWidget {
  final GlobalKey<FormState> formKey;
  final String name;
  final int year;
  final double price;
  final String kind;
  final String type;
  final String winery;
  final String grape;
  final String region;
  final String country;
  final String storage;
  final int amount;
  final String comment;
  final File? imageFrontFile;
  final File? imageBackFile;
  final String? shop;
  final String? qualification;
  final double? size;
  final String? shelfLifeStart;
  final String? shelfLifeEnd;
  final void Function(String) onNameChanged;
  final void Function(int) onYearChanged;
  final void Function(double) onPriceChanged;
  final void Function(String) onKindChanged;
  final void Function(String) onTypeChanged;
  final void Function(String) onWineryChanged;
  final void Function(String) onGrapeChanged;
  final void Function(String) onRegionChanged;
  final void Function(String) onCountryChanged;
  final void Function(String) onStorageChanged;
  final void Function(int) onAmountChanged;
  final void Function(String) onCommentChanged;
  final void Function(File?) onImageFrontPicked;
  final void Function(File?) onImageBackPicked;
  final void Function(String)? onShopChanged;
  final void Function(String)? onQualificationChanged;
  final void Function(double)? onSizeChanged;
  final void Function(String)? onShelfLifeStartChanged;
  final void Function(String)? onShelfLifeEndChanged;

  const WineForm({
    super.key,
    required this.formKey,
    required this.name,
    required this.year,
    required this.price,
    required this.kind,
    required this.type,
    required this.winery,
    required this.grape,
    required this.region,
    required this.country,
    required this.storage,
    required this.amount,
    required this.comment,
    required this.imageFrontFile,
    required this.imageBackFile,
    this.shop,
    this.qualification,
    this.size,
    this.shelfLifeStart,
    this.shelfLifeEnd,
    required this.onNameChanged,
    required this.onYearChanged,
    required this.onPriceChanged,
    required this.onKindChanged,
    required this.onTypeChanged,
    required this.onWineryChanged,
    required this.onGrapeChanged,
    required this.onRegionChanged,
    required this.onCountryChanged,
    required this.onStorageChanged,
    required this.onAmountChanged,
    required this.onCommentChanged,
    required this.onImageFrontPicked,
    required this.onImageBackPicked,
    this.onShopChanged,
    this.onQualificationChanged,
    this.onSizeChanged,
    this.onShelfLifeStartChanged,
    this.onShelfLifeEndChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Form(
      key: formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Required fields
          Container(
            decoration: BoxDecoration(
              color: AppColors.card(context),
              borderRadius: BorderRadius.circular(20),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Text('Required',
                      style: TextStyle(
                        color: Colors.redAccent,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text('Name', style: TextStyle(color: AppColors.white54(context), fontWeight: FontWeight.bold, fontSize: 12)),
                ),
                const SizedBox(height: 4),
                _buildTextField(context, 'Name', initialValue: name, onChanged: onNameChanged, validator: (v) => v == null || v.isEmpty ? 'Required' : null),
                const SizedBox(height: 16),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text('Year', style: TextStyle(color: AppColors.white54(context), fontWeight: FontWeight.bold, fontSize: 12)),
                ),
                const SizedBox(height: 4),
                _buildTextField(
                  context,
                  'Year',
                  initialValue: year.toString(),
                  keyboardType: TextInputType.number,
                  onChanged: (v) => onYearChanged(int.tryParse(v) ?? year),
                  validator: (v) {
                    if (v == null || v.isEmpty) return 'Required';
                    final val = int.tryParse(v);
                    if (val == null) return 'Invalid year';
                    if (val < 1800 || val > DateTime.now().year + 1) return 'Year out of range';
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text('Kind', style: TextStyle(color: AppColors.white54(context), fontWeight: FontWeight.bold, fontSize: 12)),
                ),
                const SizedBox(height: 4),
                _buildDropdownField(context, 'Kind', kind, WinePresets.kinds, onKindChanged),
                const SizedBox(height: 16),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text('Amount', style: TextStyle(color: AppColors.white54(context), fontWeight: FontWeight.bold, fontSize: 12)),
                ),
                const SizedBox(height: 4),
                _buildTextField(
                  context,
                  'Amount',
                  initialValue: amount.toString(),
                  keyboardType: TextInputType.number,
                  onChanged: (v) => onAmountChanged(int.tryParse(v) ?? amount),
                  validator: (v) {
                    if (v == null || v.isEmpty) return 'Required';
                    final val = int.tryParse(v);
                    if (val == null || val < 0) return 'Amount must be non-negative';
                    return null;
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),
          // Optional fields
          Container(
            decoration: BoxDecoration(
              color: AppColors.card(context),
              borderRadius: BorderRadius.circular(20),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Text('Optional',
                      style: TextStyle(
                        color: AppColors.white54(context),
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text('Type', style: TextStyle(color: AppColors.white54(context), fontWeight: FontWeight.bold, fontSize: 12)),
                ),
                const SizedBox(height: 4),
                _buildDropdownField(context, 'Type', type, WinePresets.types, onTypeChanged),
                const SizedBox(height: 16),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text('Winery', style: TextStyle(color: AppColors.white54(context), fontWeight: FontWeight.bold, fontSize: 12)),
                ),
                const SizedBox(height: 4),
                _buildTextField(context, 'Winery', initialValue: winery, onChanged: onWineryChanged),
                const SizedBox(height: 16),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text('Grape', style: TextStyle(color: AppColors.white54(context), fontWeight: FontWeight.bold, fontSize: 12)),
                ),
                const SizedBox(height: 4),
                _buildTextField(context, 'Grape', initialValue: grape, onChanged: onGrapeChanged),
                const SizedBox(height: 16),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text('Region', style: TextStyle(color: AppColors.white54(context), fontWeight: FontWeight.bold, fontSize: 12)),
                ),
                const SizedBox(height: 4),
                _buildTextField(context, 'Region', initialValue: region, onChanged: onRegionChanged),
                const SizedBox(height: 16),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text('Country', style: TextStyle(color: AppColors.white54(context), fontWeight: FontWeight.bold, fontSize: 12)),
                ),
                const SizedBox(height: 4),
                _buildTextField(context, 'Country', initialValue: country, onChanged: onCountryChanged),
                const SizedBox(height: 16),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text('Storage', style: TextStyle(color: AppColors.white54(context), fontWeight: FontWeight.bold, fontSize: 12)),
                ),
                const SizedBox(height: 4),
                _buildDropdownField(context, 'Storage', storage, WinePresets.storages, onStorageChanged),
                const SizedBox(height: 16),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text('Price (€)', style: TextStyle(color: AppColors.white54(context), fontWeight: FontWeight.bold, fontSize: 12)),
                ),
                const SizedBox(height: 4),
                _buildTextField(
                  context,
                  'Price (€)',
                  initialValue: price.toString(),
                  keyboardType: TextInputType.number,
                  onChanged: (v) => onPriceChanged(double.tryParse(v) ?? price),
                  validator: (v) {
                    if (v == null || v.isEmpty) return null;
                    final val = double.tryParse(v);
                    if (val == null || val < 0) return 'Price must be non-negative';
                    return null;
                  },
                ),
                  const SizedBox(height: 16),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text('Shop', style: TextStyle(color: AppColors.white54(context), fontWeight: FontWeight.bold, fontSize: 12)),
                  ),
                  const SizedBox(height: 4),
                  _buildTextField(context, 'Shop', initialValue: shop ?? '', onChanged: onShopChanged),
                  const SizedBox(height: 16),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text('Qualification', style: TextStyle(color: AppColors.white54(context), fontWeight: FontWeight.bold, fontSize: 12)),
                  ),
                  const SizedBox(height: 4),
                  _buildTextField(context, 'Qualification', initialValue: qualification ?? '', onChanged: onQualificationChanged),
                  const SizedBox(height: 16),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text('Size (L)', style: TextStyle(color: AppColors.white54(context), fontWeight: FontWeight.bold, fontSize: 12)),
                  ),
                  const SizedBox(height: 4),
                  _buildTextField(
                    context,
                    'Size (L)',
                    initialValue: size != null ? size!.toStringAsFixed(2) : '',
                    keyboardType: TextInputType.number,
                    onChanged: (v) => onSizeChanged?.call(double.tryParse(v) ?? 0.0),
                    validator: (v) {
                      if (v == null || v.isEmpty) return null;
                      final val = double.tryParse(v);
                      if (val == null || val < 0) return 'Size must be non-negative';
                      final regex = RegExp(r'^\d+(\.\d{1,2})?$');
                      if (!regex.hasMatch(v)) return 'Max 2 decimals';
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text('Shelf Life Start', style: TextStyle(color: AppColors.white54(context), fontWeight: FontWeight.bold, fontSize: 12)),
                  ),
                  const SizedBox(height: 4),
                  GestureDetector(
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: shelfLifeStart != null ? DateTime.tryParse(shelfLifeStart!) ?? DateTime.now() : DateTime.now(),
                        firstDate: DateTime(1900),
                        lastDate: DateTime(2100),
                      );
                      if (picked != null) {
                        onShelfLifeStartChanged?.call(picked.toIso8601String());
                      }
                    },
                    child: AbsorbPointer(
                      child: _buildTextField(
                        context,
                        'Shelf Life Start',
                        initialValue: shelfLifeStart != null ? shelfLifeStart!.split('T').first : '',
                        onChanged: (_) {},
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text('Shelf Life End', style: TextStyle(color: AppColors.white54(context), fontWeight: FontWeight.bold, fontSize: 12)),
                  ),
                  const SizedBox(height: 4),
                  GestureDetector(
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: shelfLifeEnd != null ? DateTime.tryParse(shelfLifeEnd!) ?? DateTime.now() : DateTime.now(),
                        firstDate: DateTime(1900),
                        lastDate: DateTime(2100),
                      );
                      if (picked != null) {
                        onShelfLifeEndChanged?.call(picked.toIso8601String());
                      }
                    },
                    child: AbsorbPointer(
                      child: _buildTextField(
                        context,
                        'Shelf Life End',
                        initialValue: shelfLifeEnd != null ? shelfLifeEnd!.split('T').first : '',
                        onChanged: (_) {},
                      ),
                    ),
                  ),
                const SizedBox(height: 24),
                Divider(thickness: 1, height: 1, color: AppColors.white54(context)),
                const SizedBox(height: 24),
                Text('Images', style: Theme.of(context).textTheme.titleMedium?.copyWith(color: AppColors.white(context), fontWeight: FontWeight.bold)),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(child: WineImagePicker(label: 'Front', imageFile: imageFrontFile, icon: Icons.photo_camera_front, onPicked: onImageFrontPicked, showError: (msg) => _showError(context, msg))),
                    const SizedBox(width: 16),
                    Expanded(child: WineImagePicker(label: 'Back', imageFile: imageBackFile, icon: Icons.photo_camera_back, onPicked: onImageBackPicked, showError: (msg) => _showError(context, msg))),
                  ],
                ),
                const SizedBox(height: 24),
                Text('Comment', style: Theme.of(context).textTheme.titleMedium?.copyWith(color: AppColors.white(context), fontWeight: FontWeight.bold)),
                const SizedBox(height: 16),
                _buildTextField(context, 'Comment', initialValue: comment, maxLines: 4, onChanged: onCommentChanged),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField(BuildContext context, String label, {String? initialValue, TextInputType? keyboardType, int maxLines = 1, void Function(String)? onChanged, String? Function(String?)? validator}) {
    String hint = label;
    switch (label.toLowerCase()) {
      case 'name':
        hint = 'Input name here...';
        break;
      case 'year':
        hint = 'Input year here...';
        break;
      case 'amount':
        hint = 'Input amount here...';
        break;
      case 'winery':
        hint = 'Input winery here...';
        break;
      case 'grape':
        hint = 'Input grape here...';
        break;
      case 'region':
        hint = 'Input region here...';
        break;
      case 'country':
        hint = 'Input country here...';
        break;
      case 'price (€)':
        hint = 'Input price here...';
        break;
      case 'comment':
        hint = 'Input comment here...';
        break;
      default:
        hint = 'Input $label here...';
    }
    return TextFormField(
      initialValue: initialValue,
      keyboardType: keyboardType,
      maxLines: maxLines,
      style: TextStyle(color: AppColors.white(context)),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: AppColors.white54(context)),
        filled: true,
        fillColor: AppColors.inputFill(context),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        contentPadding: const EdgeInsets.symmetric(vertical: 20, horizontal: 20),
      ),
      onChanged: onChanged,
      validator: validator,
    );
  }

  Widget _buildDropdownField(BuildContext context, String label, String value, List<String> items, void Function(String) onChanged) {
    final safeValue = items.contains(value) ? value : items.first;
    return DropdownButtonFormField<String>(
      decoration: InputDecoration(
        hintText: label,
        hintStyle: TextStyle(color: AppColors.white54(context)),
        filled: true,
        fillColor: AppColors.inputFill(context),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        contentPadding: const EdgeInsets.symmetric(vertical: 20, horizontal: 20),
      ),
      dropdownColor: AppColors.inputFill(context),
      style: TextStyle(color: AppColors.white(context)),
      value: safeValue,
      items: items.map((e) => DropdownMenuItem(value: e, child: Text(e, style: TextStyle(color: AppColors.white(context))))).toList(),
      onChanged: (v) { if (v != null) onChanged(v); },
      borderRadius: BorderRadius.circular(16),
    );
  }

  void _showError(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }
}
