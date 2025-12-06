import 'package:flutter/material.dart';
import 'dart:io';
import 'package:joostwineappv3/core/constants/color_constants.dart';

class WineDetailImage extends StatelessWidget {
  final String path;
  final bool large;
  final bool fullScreen;
  const WineDetailImage({Key? key, required this.path, this.large = false, this.fullScreen = false}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final double width = fullScreen
        ? size.width * 0.9
        : (large ? 180 : 120);
    final double height = fullScreen
        ? size.height * 0.7
        : (large ? 240 : 160);
    final borderRadius = BorderRadius.circular(18);
    if (path.startsWith('http')) {
      return ClipRRect(
        borderRadius: borderRadius,
        child: Image.network(
          path,
          width: width,
          height: height,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) => Container(
            width: width,
            height: height,
            color: AppColors.card(context),
            child: Icon(Icons.broken_image, color: AppColors.white(context), size: 40),
          ),
        ),
      );
    } else {
      return ClipRRect(
        borderRadius: borderRadius,
        child: Image.file(
          File(path),
          width: width,
          height: height,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) => Container(
            width: width,
            height: height,
            color: AppColors.card(context),
            child: Icon(Icons.broken_image, color: AppColors.white(context), size: 40),
          ),
        ),
      );
    }
  }
}
