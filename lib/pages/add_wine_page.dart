import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import '../constants.dart';
import '../db/wine_database.dart';

class AddWinePage extends StatefulWidget {
  final Function() onWineAdded;
  final Wine? wineToEdit;
  const AddWinePage({super.key, required this.onWineAdded, this.wineToEdit});

  @override
  _AddWinePageState createState() => _AddWinePageState();
}

class _AddWinePageState extends State<AddWinePage> {

  void _showError(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
    }
  }
  final _formKey = GlobalKey<FormState>();
  String _name = '';
  int _year = DateTime.now().year;
  double _price = 0.0;
  String _kind = 'Red';
  String _type = '';
  String _winery = '';
  String _grape = '';
  String _region = '';
  String _country = '';
  String _storage = '';
  int _amount = 1;
  String _comment = '';
  File? _imageFrontFile;
  File? _imageBackFile;

  @override
  void initState() {
    super.initState();
    if (widget.wineToEdit != null) {
      final wine = widget.wineToEdit!;
      _name = wine.name;
      _year = wine.year;
      _price = wine.price;
      _kind = wine.kind;
      _type = wine.type;
      _winery = wine.winery;
      _grape = wine.grape;
      _region = wine.region;
      _country = wine.country;
      _storage = wine.storage;
      _amount = wine.amount;
      _comment = wine.comment;
      if (wine.imageFront != null && wine.imageFront!.isNotEmpty) {
        _imageFrontFile = File(wine.imageFront!);
      }
      if (wine.imageBack != null && wine.imageBack!.isNotEmpty) {
        _imageBackFile = File(wine.imageBack!);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background(context),
      body: SafeArea(
        child: Stack(
          children: [
            SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 24.0),
                child: Form(
                  key: _formKey,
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
                          children: [
                            IconButton(
                              icon: Icon(Icons.arrow_back, color: AppColors.white(context)),
                              onPressed: () async {
                                try {
                                  Navigator.of(context).pop();
                                } catch (e) {
                                  _showError('Failed to go back.');
                                }
                              },
                            ),
                            const SizedBox(width: 8),
                            Text(widget.wineToEdit != null ? 'Edit Wine' : 'Add Wine',
                              style: TextStyle(
                                color: AppColors.white(context),
                                fontSize: 28,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 32),
                      // Second block: Required fields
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
                                    color: kRedAccent,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Align(
                              alignment: Alignment.centerLeft,
                              child: Text('Name', style: TextStyle(color: kRedAccent, fontWeight: FontWeight.bold, fontSize: 12)),
                            ),
                            const SizedBox(height: 4),
                            _buildTextField('Name', initialValue: _name, onChanged: (v) => _name = v, validator: (v) => v == null || v.isEmpty ? 'Required' : null),
                            const SizedBox(height: 16),
                            Align(
                              alignment: Alignment.centerLeft,
                              child: Text('Year', style: TextStyle(color: kRedAccent, fontWeight: FontWeight.bold, fontSize: 12)),
                            ),
                            const SizedBox(height: 4),
                            _buildTextField('Year',
                              initialValue: _year.toString(),
                              keyboardType: TextInputType.number,
                              onChanged: (v) => _year = int.tryParse(v) ?? _year,
                              validator: (v) => v == null || v.isEmpty ? 'Required' : null),
                            const SizedBox(height: 16),
                            Align(
                              alignment: Alignment.centerLeft,
                              child: Text('Kind', style: TextStyle(color: kRedAccent, fontWeight: FontWeight.bold, fontSize: 12)),
                            ),
                            const SizedBox(height: 4),
                            _buildDropdownField('Kind', _kind, ['Red', 'White', 'Rosé'], (v) => setState(() => _kind = v)),
                            const SizedBox(height: 16),
                            Align(
                              alignment: Alignment.centerLeft,
                              child: Text('Amount', style: TextStyle(color: kRedAccent, fontWeight: FontWeight.bold, fontSize: 12)),
                            ),
                            const SizedBox(height: 4),
                            _buildTextField('Amount',
                              initialValue: _amount.toString(),
                              keyboardType: TextInputType.number,
                              onChanged: (v) => _amount = int.tryParse(v) ?? 1,
                              validator: (v) => v == null || v.isEmpty ? 'Required' : null),
                          ],
                        ),
                      ),
                      const SizedBox(height: 32),
                      // Third block: Other fields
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
                            _buildDropdownField('Type', _type.isEmpty ? 'Standard' : _type, ['Standard', 'Dessert', 'Sparkling'], (v) => setState(() => _type = v)),
                            const SizedBox(height: 16),
                            Align(
                              alignment: Alignment.centerLeft,
                              child: Text('Winery', style: TextStyle(color: AppColors.white54(context), fontWeight: FontWeight.bold, fontSize: 12)),
                            ),
                            const SizedBox(height: 4),
                            _buildTextField('Winery', initialValue: _winery, onChanged: (v) => _winery = v),
                            const SizedBox(height: 16),
                            Align(
                              alignment: Alignment.centerLeft,
                              child: Text('Grape', style: TextStyle(color: AppColors.white54(context), fontWeight: FontWeight.bold, fontSize: 12)),
                            ),
                            const SizedBox(height: 4),
                            _buildTextField('Grape', initialValue: _grape, onChanged: (v) => _grape = v),
                            const SizedBox(height: 16),
                            Align(
                              alignment: Alignment.centerLeft,
                              child: Text('Region', style: TextStyle(color: AppColors.white54(context), fontWeight: FontWeight.bold, fontSize: 12)),
                            ),
                            const SizedBox(height: 4),
                            _buildTextField('Region', initialValue: _region, onChanged: (v) => _region = v),
                            const SizedBox(height: 16),
                            Align(
                              alignment: Alignment.centerLeft,
                              child: Text('Country', style: TextStyle(color: AppColors.white54(context), fontWeight: FontWeight.bold, fontSize: 12)),
                            ),
                            const SizedBox(height: 4),
                            _buildTextField('Country', initialValue: _country, onChanged: (v) => _country = v),
                            const SizedBox(height: 16),
                            Align(
                              alignment: Alignment.centerLeft,
                              child: Text('Storage', style: TextStyle(color: AppColors.white54(context), fontWeight: FontWeight.bold, fontSize: 12)),
                            ),
                            const SizedBox(height: 4),
                            _buildDropdownField('Storage', _storage.isEmpty ? 'Standard' : _storage, ['Standard', 'Preserve', 'Archive'], (v) => setState(() => _storage = v)),
                            const SizedBox(height: 16),
                            Align(
                              alignment: Alignment.centerLeft,
                              child: Text('Price (€)', style: TextStyle(color: AppColors.white54(context), fontWeight: FontWeight.bold, fontSize: 12)),
                            ),
                            const SizedBox(height: 4),
                            _buildTextField('Price (€)',
                              initialValue: _price.toString(),
                              keyboardType: TextInputType.number,
                              onChanged: (v) => _price = double.tryParse(v) ?? 0.0),
                            const SizedBox(height: 24),
                            Divider(thickness: 1, height: 1, color: AppColors.white54(context)),
                            const SizedBox(height: 24),
                            Align(
                              alignment: Alignment.centerLeft,
                              child: Text('Images', style: TextStyle(color: AppColors.white(context), fontWeight: FontWeight.bold, fontSize: 14)),
                            ),
                            const SizedBox(height: 8),
                            Text('Images', style: Theme.of(context).textTheme.titleMedium?.copyWith(color: AppColors.white(context), fontWeight: FontWeight.bold)),
                            const SizedBox(height: 16),
                            Row(
                              children: [
                                Expanded(child: _buildImagePicker('Front', _imageFrontFile, Icons.photo_camera_front, (file) => setState(() => _imageFrontFile = file))),
                                const SizedBox(width: 16),
                                Expanded(child: _buildImagePicker('Back', _imageBackFile, Icons.photo_camera_back, (file) => setState(() => _imageBackFile = file))),
                              ],
                            ),
                            const SizedBox(height: 24),
                            Align(
                              alignment: Alignment.centerLeft,
                              child: Text('Comment', style: TextStyle(color: AppColors.white(context), fontWeight: FontWeight.bold, fontSize: 14)),
                            ),
                            const SizedBox(height: 8),
                            Text('Comment', style: Theme.of(context).textTheme.titleMedium?.copyWith(color: AppColors.white(context), fontWeight: FontWeight.bold)),
                            const SizedBox(height: 16),
                            _buildTextField('Comment',
                              initialValue: _comment,
                              maxLines: 4,
                              onChanged: (v) => _comment = v),
                          ],
                        ),
                      ),
                      const SizedBox(height: 80), // Space for sticky button
                    ],
                  ),
                ),
              ),
            ),
            // Always visible sticky Save/Update Button
            Positioned(
              left: 0,
              right: 0,
              bottom: 60, // Move the sticky button higher (e.g., 60px from bottom)
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 42.0),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    icon: Icon(Icons.save, color: AppColors.white(context)),
                    label: Text(widget.wineToEdit != null ? 'Update' : 'Save', style: TextStyle(color: AppColors.white(context))),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: kRedAccent,
                      foregroundColor: AppColors.white(context),
                      padding: const EdgeInsets.symmetric(vertical: 18),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      elevation: 8,
                      shadowColor: Colors.black45,
                    ),
                    onPressed: () async {
                      if (_formKey.currentState?.validate() ?? false) {
                        try {
                          final wine = Wine(
                            id: widget.wineToEdit?.id,
                            name: _name,
                            year: _year,
                            price: _price,
                            kind: _kind,
                            type: _type,
                            winery: _winery,
                            grape: _grape,
                            region: _region,
                            country: _country,
                            storage: _storage,
                            amount: _amount,
                            comment: _comment,
                            imageFront: _imageFrontFile?.path,
                            imageBack: _imageBackFile?.path,
                          );
                          if (widget.wineToEdit != null) {
                            await WineDatabase.updateWine(wine);
                            widget.onWineAdded();
                            Navigator.of(context).pop(wine);
                          } else {
                            await WineDatabase.insertWine(wine);
                            widget.onWineAdded();
                            Navigator.of(context).pop();
                          }
                        } catch (e) {
                          _showError('Failed to save wine.');
                        }
                      }
                    },
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

    Widget _buildTextField(String label, {String? initialValue, TextInputType? keyboardType, int maxLines = 1, void Function(String)? onChanged, String? Function(String?)? validator}) {
      // Use more descriptive hint text based on label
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

    Widget _buildDropdownField(String label, String value, List<String> items, void Function(String) onChanged) {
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
        initialValue: value,
        items: items.map((e) => DropdownMenuItem(value: e, child: Text(e, style: TextStyle(color: AppColors.white(context))))).toList(),
        onChanged: (v) { if (v != null) onChanged(v); },
        borderRadius: BorderRadius.circular(16),
      );
    }

    Widget _buildImagePicker(String label, File? imageFile, IconData icon, void Function(File?) onPicked) {
      return Column(
        children: [
          GestureDetector(
            onTap: () async {
              try {
                final picker = ImagePicker();
                final pickedFile = await picker.pickImage(source: ImageSource.gallery);
                if (pickedFile != null) {
                  onPicked(File(pickedFile.path));
                }
              } catch (e) {
                _showError('Failed to pick image.');
              }
            },
            child: imageFile == null
                ? Container(
                    height: 100,
                    decoration: BoxDecoration(
                      color: AppColors.inputFill(context),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.white54(context)),
                    ),
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(icon, size: 32, color: AppColors.white54(context)),
                          const SizedBox(height: 8),
                          Text('Add $label Image', style: TextStyle(color: AppColors.white54(context))),
                        ],
                      ),
                    ),
                  )
                : ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.file(imageFile, height: 100, fit: BoxFit.cover, width: double.infinity),
                  ),
          ),
          const SizedBox(height: 8),
          Text(label, style: TextStyle(color: AppColors.white54(context))),
        ],
      );
    }
}
