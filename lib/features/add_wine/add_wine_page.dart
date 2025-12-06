import 'package:flutter/material.dart';
import 'dart:io';
import 'package:joostwineappv3/core/constants/color_constants.dart';
import 'package:joostwineappv3/core/constants/wine_presets.dart';
import 'package:joostwineappv3/data/services/wine_service.dart';
import 'package:joostwineappv3/data/models/wines.dart';
import 'components/wine_form.dart';
import 'components/wine_form_model.dart';
import 'package:go_router/go_router.dart';


class AddWinePage extends StatefulWidget {
  final Function() onWineAdded;
  final Wine? wineToEdit;
  const AddWinePage({super.key, required this.onWineAdded, this.wineToEdit});

  @override
  _AddWinePageState createState() => _AddWinePageState();
}

class _AddWinePageState extends State<AddWinePage> {
  final _formKey = GlobalKey<FormState>();
  WineFormModel _formModel = WineFormModel(
    year: null,
    price: WinePresets.defaultPrice,
    kind: WinePresets.defaultKind,
    type: WinePresets.defaultType,
    storage: WinePresets.defaultStorage,
    amount: WinePresets.defaultAmount,
    shop: '',
    qualification: '',
    size: null,
    shelfLifeStart: null,
    shelfLifeEnd: null,
  );
  File? _imageFrontFile;
  File? _imageBackFile;
  final WineService _wineService = WineService();

  void _showError(String message, [Object? error]) {
    if (error != null) debugPrint(error.toString());
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
    }
  }

  @override
  void initState() {
    super.initState();
    if (widget.wineToEdit != null) {
      final wine = widget.wineToEdit!;
      _formModel = WineFormModel.fromWine(wine);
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
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isTablet = constraints.maxWidth > 600;
            final isDesktop = constraints.maxWidth > 1024;
            final horizontalPadding = isDesktop ? constraints.maxWidth * 0.2 : isTablet ? constraints.maxWidth * 0.1 : 16.0;
            final buttonHorizontalPadding = isDesktop ? constraints.maxWidth * 0.25 : isTablet ? constraints.maxWidth * 0.15 : 42.0;
            final headerFontSize = isDesktop ? 36.0 : isTablet ? 32.0 : 28.0;
            final verticalPadding = isDesktop ? 40.0 : isTablet ? 32.0 : 24.0;
            final formSpacing = isDesktop ? 48.0 : isTablet ? 32.0 : 16.0;
            return Stack(
              children: [
                SingleChildScrollView(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: horizontalPadding, vertical: verticalPadding),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Top block: Header
                        Container(
                          decoration: BoxDecoration(
                            color: AppColors.card(context),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          padding: EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                          child: Row(
                            children: [
                              IconButton(
                                icon: Icon(Icons.arrow_back, color: AppColors.white(context)),
                                onPressed: () {
                                  context.pop();
                                },
                              ),
                              SizedBox(width: isTablet ? 16 : 8),
                              Text(
                                widget.wineToEdit != null ? 'Edit Wine' : 'Add Wine',
                                style: TextStyle(
                                  color: AppColors.white(context),
                                  fontSize: headerFontSize,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: formSpacing),
                        WineForm(
                          formKey: _formKey,
                          name: _formModel.name,
                          year: _formModel.year,
                          price: _formModel.price,
                          kind: _formModel.kind,
                          type: _formModel.type,
                          winery: _formModel.winery,
                          grape: _formModel.grape,
                          region: _formModel.region,
                          country: _formModel.country,
                          storage: _formModel.storage,
                          amount: _formModel.amount,
                          comment: _formModel.comment,
                          imageFrontFile: _imageFrontFile,
                          imageBackFile: _imageBackFile,
                          shop: _formModel.shop,
                          qualification: _formModel.qualification,
                          size: _formModel.size,
                          shelfLifeStart: _formModel.shelfLifeStart != null ? _formModel.shelfLifeStart.toString() : null,
                          shelfLifeEnd: _formModel.shelfLifeEnd != null ? _formModel.shelfLifeEnd.toString() : null,
                          onNameChanged: (v) => setState(() => _formModel.name = v),
                          onYearChanged: (v) => setState(() => _formModel.year = v),
                          onPriceChanged: (v) => setState(() => _formModel.price = v),
                          onKindChanged: (v) => setState(() => _formModel.kind = v),
                          onTypeChanged: (v) => setState(() => _formModel.type = v),
                          onWineryChanged: (v) => setState(() => _formModel.winery = v),
                          onGrapeChanged: (v) => setState(() => _formModel.grape = v),
                          onRegionChanged: (v) => setState(() => _formModel.region = v),
                          onCountryChanged: (v) => setState(() => _formModel.country = v),
                          onStorageChanged: (v) => setState(() => _formModel.storage = v),
                          onAmountChanged: (v) => setState(() => _formModel.amount = v),
                          onCommentChanged: (v) => setState(() => _formModel.comment = v),
                          onImageFrontPicked: (file) => setState(() => _imageFrontFile = file),
                          onImageBackPicked: (file) => setState(() => _imageBackFile = file),
                          onShopChanged: (v) => setState(() => _formModel.shop = v),
                          onQualificationChanged: (v) => setState(() => _formModel.qualification = v),
                          onSizeChanged: (v) => setState(() => _formModel.size = v),
                          onShelfLifeStartChanged: (v) => setState(() => _formModel.shelfLifeStart = v.isEmpty ? null : int.tryParse(v)),
                          onShelfLifeEndChanged: (v) => setState(() => _formModel.shelfLifeEnd = v.isEmpty ? null : int.tryParse(v)),
                        ),
                        SizedBox(height: isTablet ? 120 : 80), // Space for sticky button
                      ],
                    ),
                  ),
                ),
                // Always visible sticky Save/Update Button
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: isTablet ? 80 : 60,
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: buttonHorizontalPadding),
                    child: SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        icon: Icon(Icons.save, color: Colors.white),
                        label: Text(
                          widget.wineToEdit != null ? 'Update' : 'Save',
                          style: TextStyle(color: Colors.white, fontSize: isTablet ? 22 : 18),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: kRedAccent,
                          foregroundColor: Colors.white,
                          padding: EdgeInsets.symmetric(vertical: isTablet ? 24 : 18),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                          elevation: 8,
                          shadowColor: Colors.black45,
                        ),
                        onPressed: () async {
                          if (_formKey.currentState?.validate() ?? false) {
                            try {
                              final wine = Wine(
                                id: widget.wineToEdit?.id,
                                name: _formModel.name,
                                year: _formModel.year,
                                price: _formModel.price,
                                kind: _formModel.kind,
                                type: _formModel.type,
                                winery: _formModel.winery,
                                grape: _formModel.grape,
                                region: _formModel.region,
                                country: _formModel.country,
                                storage: _formModel.storage,
                                amount: _formModel.amount,
                                comment: _formModel.comment,
                                imageFront: _imageFrontFile?.path,
                                imageBack: _imageBackFile?.path,
                                shop: _formModel.shop,
                                qualification: _formModel.qualification,
                                size: _formModel.size,
                                shelfLifeStart: _formModel.shelfLifeStart,
                                shelfLifeEnd: _formModel.shelfLifeEnd,
                              );
                              if (widget.wineToEdit != null) {
                                await _wineService.updateWine(wine);
                                widget.onWineAdded();
                                context.pop(wine);
                              } else {
                                await _wineService.insertWine(wine);
                                widget.onWineAdded();
                                context.pop();
                              }
                            } catch (e) {
                              _showError('Failed to save wine.', e);
                            }
                          }
                        },
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
