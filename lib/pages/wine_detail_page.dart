import 'package:flutter/material.dart';
import 'dart:io';
import '../db/wine_database.dart';
import 'add_wine_page.dart';
import 'full_screen_image_page.dart';

class WineDetailPage extends StatelessWidget {
  final Wine wine;
  const WineDetailPage({super.key, required this.wine});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF181818),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 16.0),
            child: Container(
              constraints: BoxConstraints(
                minHeight: MediaQuery.of(context).size.height * 0.92,
                maxWidth: 700,
              ),
              decoration: BoxDecoration(
                color: const Color(0xFF232323),
                borderRadius: BorderRadius.circular(36),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.4),
                    blurRadius: 24,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 48),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.arrow_back, color: Colors.white, size: 34),
                        iconSize: 34,
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                      IconButton(
                        icon: const Icon(Icons.edit, color: Colors.white, size: 30),
                        tooltip: 'Edit Wine',
                        iconSize: 30,
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (context) => AddWinePage(
                                userId: wine.userId,
                                onWineAdded: () {},
                                wineToEdit: wine,
                              ),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  if ((wine.imageFront != null && wine.imageFront!.isNotEmpty) || (wine.imageBack != null && wine.imageBack!.isNotEmpty))
                    Center(
                      child: SizedBox(
                        height: 260,
                        child: LayoutBuilder(
                          builder: (context, constraints) {
                            return ConstrainedBox(
                              constraints: const BoxConstraints(maxHeight: 260),
                              child: _swipeableImages([
                                if (wine.imageFront != null && wine.imageFront!.isNotEmpty) wine.imageFront!,
                                if (wine.imageBack != null && wine.imageBack!.isNotEmpty) wine.imageBack!,
                              ]),
                            );
                          },
                        ),
                      ),
                    ),
                  const SizedBox(height: 32),
                  Center(
                    child: Text(
                      wine.name,
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 40, letterSpacing: 1.2),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Center(
                    child: Text(
                      '${wine.year}  •  ${wine.kind}',
                      style: const TextStyle(color: Colors.white70, fontSize: 22, fontWeight: FontWeight.w600, letterSpacing: 1.1),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(height: 32),
                  Divider(color: Colors.white24, thickness: 1.2),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Expanded(child: _detailTile('Type', wine.type, large: true)),
                      const SizedBox(width: 24),
                      Expanded(child: _detailTile('Winery', wine.winery, large: true)),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Expanded(child: _detailTile('Grape', wine.grape, large: true)),
                      const SizedBox(width: 24),
                      Expanded(child: _detailTile('Region', wine.region, large: true)),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Expanded(child: _detailTile('Country', wine.country, large: true)),
                      const SizedBox(width: 24),
                      Expanded(child: _detailTile('Storage', wine.storage, large: true)),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Expanded(child: _detailTile('Amount', wine.amount.toString(), large: true)),
                      const SizedBox(width: 24),
                      Expanded(child: _detailTile('Price', '€${wine.price.toStringAsFixed(2)}', large: true)),
                    ],
                  ),
                  const SizedBox(height: 24),
                  _detailTile('Comment', wine.comment, large: true),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _swipeableImages(List<String> imagePaths) {
    final pageController = PageController();
    int currentPage = 0;
    return StatefulBuilder(
      builder: (context, setState) {
        return Column(
          children: [
            SizedBox(
              height: 220,
              child: PageView.builder(
                controller: pageController,
                itemCount: imagePaths.length,
                onPageChanged: (index) => setState(() => currentPage = index),
                itemBuilder: (context, index) {
                  final path = imagePaths[index];
                  return GestureDetector(
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => FullScreenImagePage(
                            imagePaths: imagePaths,
                            initialIndex: index,
                          ),
                        ),
                      );
                    },
                    child: _wineImage(path, large: true),
                  );
                },
              ),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(imagePaths.length, (i) => Container(
                width: 14,
                height: 14,
                margin: const EdgeInsets.symmetric(horizontal: 6),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: i == currentPage ? Colors.white : Colors.white.withOpacity(0.4),
                  border: Border.all(color: Colors.white24, width: 1),
                ),
              )),
            ),
          ],
        );
      },
    );
  }

  Widget _detailTile(String label, String value, {bool large = false}) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF2C2C2C),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.18),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      padding: EdgeInsets.symmetric(
        vertical: large ? 22 : 14,
        horizontal: large ? 20 : 12,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(color: Colors.white70, fontSize: large ? 17 : 13, fontWeight: FontWeight.w600, letterSpacing: 0.5)),
          const SizedBox(height: 8),
          Text(
            value.isEmpty ? '-' : value,
            style: TextStyle(
              color: Colors.white,
              fontSize: large ? 22 : 16,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.7,
            ),
          ),
        ],
      ),
    );
  }

  Widget _wineImage(String path, {bool large = false}) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: large ? 16 : 8),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(large ? 24 : 16),
        child: _buildImage(path, large: large),
      ),
    );
  }

  Widget _buildImage(String path, {bool fullScreen = false, bool large = false}) {
    final double width = fullScreen
        ? MediaQueryData.fromWindow(WidgetsBinding.instance.window).size.width * 0.9
        : (large ? 180 : 120);
    final double height = fullScreen
        ? MediaQueryData.fromWindow(WidgetsBinding.instance.window).size.height * 0.7
        : (large ? 240 : 160);
    if (path.startsWith('http')) {
      return Image.network(
        path,
        width: width,
        height: height,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => Container(
          width: width,
          height: height,
          color: Colors.grey[800],
          child: const Icon(Icons.broken_image, color: Colors.white, size: 40),
        ),
      );
    } else {
      return Image.file(
        File(path),
        width: width,
        height: height,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => Container(
          width: width,
          height: height,
          color: Colors.grey[800],
          child: const Icon(Icons.broken_image, color: Colors.white, size: 40),
        ),
      );
    }
  }
}