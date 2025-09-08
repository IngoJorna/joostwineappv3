import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
// import '../db/wine_database.dart'; // Removed duplicate import

import '../db/wine_database.dart';

class AddWinePage extends StatefulWidget {
  final int userId;
  final Function() onWineAdded;
  final Wine? wineToEdit;
  const AddWinePage({Key? key, required this.userId, required this.onWineAdded, this.wineToEdit}) : super(key: key);

  @override
  _AddWinePageState createState() => _AddWinePageState();
}

class _AddWinePageState extends State<AddWinePage> {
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
    final ValueNotifier<bool> showStickyButton = ValueNotifier(false);
    final ScrollController scrollController = ScrollController();
    final saveButtonKey = GlobalKey();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Listen to scroll and check if the save button is visible
      scrollController.addListener(() {
        final RenderBox? renderBox = saveButtonKey.currentContext?.findRenderObject() as RenderBox?;
        if (renderBox != null) {
          final position = renderBox.localToGlobal(Offset.zero);
          final screenHeight = MediaQuery.of(context).size.height;
          // If the bottom of the button is below the screen, show sticky
          if (position.dy + renderBox.size.height > screenHeight - 16) {
            if (!showStickyButton.value) showStickyButton.value = true;
          } else {
            if (showStickyButton.value) showStickyButton.value = false;
          }
        }
      });
    });

    return Scaffold(
      backgroundColor: const Color(0xFF181818),
      body: Center(
        child: Stack(
          children: [
            NotificationListener<ScrollNotification>(
              onNotification: (notification) {
                // Trigger scrollController listener
                return false;
              },
              child: SingleChildScrollView(
                controller: scrollController,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 60.0),
                  child: Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFF2C2C2C),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.start,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.arrow_back, color: Colors.white),
                                onPressed: () => Navigator.of(context).pop(),
                              ),
                              const SizedBox(width: 8),
                              Text(widget.wineToEdit != null ? 'Edit Wine' : 'Add Wine',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 28,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 20), // Reduced from 28
                          // Removed one SizedBox(height: 28)
                          _buildTextField('Name', initialValue: _name, onChanged: (v) => _name = v, validator: (v) => v == null || v.isEmpty ? 'Required' : null),
                          const SizedBox(height: 16),
                          _buildTextField('Year',
                            initialValue: _year.toString(),
                            keyboardType: TextInputType.number,
                            onChanged: (v) => _year = int.tryParse(v) ?? _year,
                            validator: (v) => v == null || v.isEmpty ? 'Required' : null),
                          const SizedBox(height: 16),
                          _buildDropdownField('Kind', _kind, ['Red', 'White', 'Rosé'], (v) => setState(() => _kind = v)),
                          const SizedBox(height: 16),
                          _buildDropdownField('Type', _type.isEmpty ? 'Standard' : _type, ['Standard', 'Dessert', 'Sparkling'], (v) => setState(() => _type = v)),
                          const SizedBox(height: 16),
                          _buildTextField('Winery', initialValue: _winery, onChanged: (v) => _winery = v),
                          const SizedBox(height: 16),
                          _buildTextField('Grape', initialValue: _grape, onChanged: (v) => _grape = v),
                          const SizedBox(height: 16),
                          _buildTextField('Region', initialValue: _region, onChanged: (v) => _region = v),
                          const SizedBox(height: 16),
                          _buildTextField('Country', initialValue: _country, onChanged: (v) => _country = v),
                          const SizedBox(height: 16),
                          _buildDropdownField('Storage', _storage.isEmpty ? 'Standard' : _storage, ['Standard', 'Preserve', 'Archive'], (v) => setState(() => _storage = v)),
                          const SizedBox(height: 16),
                          _buildTextField('Amount',
                            initialValue: _amount.toString(),
                            keyboardType: TextInputType.number,
                            onChanged: (v) => _amount = int.tryParse(v) ?? 1,
                            validator: (v) => v == null || v.isEmpty ? 'Required' : null),
                          const SizedBox(height: 16),
                          _buildTextField('Price (€)',
                            initialValue: _price.toString(),
                            keyboardType: TextInputType.number,
                            onChanged: (v) => _price = double.tryParse(v) ?? 0.0),
                          const SizedBox(height: 24),
                          Divider(thickness: 1, height: 1, color: Colors.white12),
                          const SizedBox(height: 24),
                          Text('Images', style: Theme.of(context).textTheme.titleMedium?.copyWith(color: Colors.white, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              Expanded(child: _buildImagePicker('Front', _imageFrontFile, Icons.photo_camera_front, (file) => setState(() => _imageFrontFile = file))),
                              const SizedBox(width: 16),
                              Expanded(child: _buildImagePicker('Back', _imageBackFile, Icons.photo_camera_back, (file) => setState(() => _imageBackFile = file))),
                            ],
                          ),
                          const SizedBox(height: 24),
                          Text('Comment', style: Theme.of(context).textTheme.titleMedium?.copyWith(color: Colors.white, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 16),
                          _buildTextField('Comment',
                            initialValue: _comment,
                            maxLines: 4,
                            onChanged: (v) => _comment = v),
                          const SizedBox(height: 32),
                          SizedBox(
                            key: saveButtonKey,
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              icon: const Icon(Icons.save, color: Colors.white),
                              label: Text(widget.wineToEdit != null ? 'Update' : 'Save', style: const TextStyle(color: Colors.white)),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.red,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(vertical: 18),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                              ),
                              onPressed: () async {
                                if (_formKey.currentState?.validate() ?? false) {
                                  final wine = Wine(
                                    id: widget.wineToEdit?.id,
                                    userId: widget.userId,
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
                                  } else {
                                    await WineDatabase.insertWine(wine);
                                  }
                                  widget.onWineAdded();
                                  Navigator.of(context).pop();
                                }
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            // Sticky Save Button
            Positioned(
              left: 0,
              right: 0,
              bottom: 60, // Move the sticky button higher (e.g., 40px from bottom)
              child: ValueListenableBuilder<bool>(
                valueListenable: showStickyButton,
                builder: (context, show, child) {
                  if (!show) return const SizedBox.shrink();
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 42.0),
                    child: SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        icon: const Icon(Icons.save, color: Colors.white),
                        label: Text(widget.wineToEdit != null ? 'Update' : 'Save', style: const TextStyle(color: Colors.white)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 18),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                          elevation: 8,
                          shadowColor: Colors.black45,
                        ),
                        onPressed: () async {
                          if (_formKey.currentState?.validate() ?? false) {
                            final wine = Wine(
                              id: widget.wineToEdit?.id,
                              userId: widget.userId,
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
                            } else {
                              await WineDatabase.insertWine(wine);
                            }
                            widget.onWineAdded();
                            Navigator.of(context).pop();
                          }
                        },
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

    Widget _buildTextField(String label, {String? initialValue, TextInputType? keyboardType, int maxLines = 1, void Function(String)? onChanged, String? Function(String?)? validator}) {
      return TextFormField(
        initialValue: initialValue,
        keyboardType: keyboardType,
        maxLines: maxLines,
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          hintText: label,
          hintStyle: const TextStyle(color: Colors.white54),
          filled: true,
          fillColor: const Color(0xFF222222),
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
          hintStyle: const TextStyle(color: Colors.white54),
          filled: true,
          fillColor: const Color(0xFF222222),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide.none,
          ),
          contentPadding: const EdgeInsets.symmetric(vertical: 20, horizontal: 20),
        ),
        dropdownColor: const Color(0xFF222222),
        style: const TextStyle(color: Colors.white),
        value: value,
        items: items.map((e) => DropdownMenuItem(value: e, child: Text(e, style: const TextStyle(color: Colors.white)))).toList(),
        onChanged: (v) { if (v != null) onChanged(v); },
        borderRadius: BorderRadius.circular(16),
      );
    }

    Widget _buildImagePicker(String label, File? imageFile, IconData icon, void Function(File?) onPicked) {
  // final theme = Theme.of(context); // Removed unused variable
      return Column(
        children: [
          GestureDetector(
            onTap: () async {
              final picker = ImagePicker();
              final pickedFile = await picker.pickImage(source: ImageSource.gallery);
              if (pickedFile != null) {
                onPicked(File(pickedFile.path));
              }
            },
            child: imageFile == null
                ? Container(
                    height: 100,
                    decoration: BoxDecoration(
                      color: const Color(0xFF222222),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.white24),
                    ),
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(icon, size: 32, color: Colors.white54),
                          const SizedBox(height: 8),
                          Text('Add $label Image', style: const TextStyle(color: Colors.white54)),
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
          Text(label, style: const TextStyle(color: Colors.white54)),
        ],
      );
    }
}
