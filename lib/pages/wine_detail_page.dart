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
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 32.0, vertical: 24.0),
            child: Container(
              constraints: BoxConstraints(
                minHeight: MediaQuery.of(context).size.height * 0.85,
                maxWidth: 600,
              ),
              decoration: BoxDecoration(
                color: const Color(0xFF181818),
                borderRadius: BorderRadius.circular(32),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 40),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.arrow_back, color: Colors.white),
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                      IconButton(
                        icon: const Icon(Icons.edit, color: Colors.white),
                        tooltip: 'Edit Wine',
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
                  if ((wine.imageFront != null && wine.imageFront!.isNotEmpty) || (wine.imageBack != null && wine.imageBack!.isNotEmpty))
                    Center(
                      child: SizedBox(
                        height: 180,
                        child: LayoutBuilder(
                          builder: (context, constraints) {
                            return ConstrainedBox(
                              constraints: BoxConstraints(maxHeight: 180),
                              child: _swipeableImages([
                                if (wine.imageFront != null && wine.imageFront!.isNotEmpty) wine.imageFront!,
                                if (wine.imageBack != null && wine.imageBack!.isNotEmpty) wine.imageBack!,
                              ]),
                            );
                          },
                        ),
                      ),
                    ),
                  const SizedBox(height: 24),
                  Center(
                    child: Text(
                      wine.name,
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 32),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Center(
                    child: Text(
                      '${wine.year}  •  ${wine.kind}',
                      style: const TextStyle(color: Colors.white70, fontSize: 18),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Divider(color: Colors.white24, thickness: 1),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(child: _detailTile('Type', wine.type)),
                      const SizedBox(width: 16),
                      Expanded(child: _detailTile('Winery', wine.winery)),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(child: _detailTile('Grape', wine.grape)),
                      const SizedBox(width: 16),
                      Expanded(child: _detailTile('Region', wine.region)),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(child: _detailTile('Country', wine.country)),
                      const SizedBox(width: 16),
                      Expanded(child: _detailTile('Storage', wine.storage)),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(child: _detailTile('Amount', wine.amount.toString())),
                      const SizedBox(width: 16),
                      Expanded(child: _detailTile('Price', '€${wine.price.toStringAsFixed(2)}')),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(child: _detailTile('Comment', wine.comment)),
                    ],
                  ),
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
              height: 150,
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
                          builder: (_) => FullScreenImagePage(imagePath: path),
                        ),
                      );
                    },
                    child: _wineImage(path),
                  );
                },
              ),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(imagePaths.length, (i) => Container(
                width: 10,
                height: 10,
                margin: const EdgeInsets.symmetric(horizontal: 4),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: i == currentPage ? Colors.white : Colors.white.withOpacity(0.5),
                ),
              )),
            ),
          ],
        );
      },
    );
  }

  Widget _detailTile(String label, String value) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF222222),
        borderRadius: BorderRadius.circular(16),
      ),
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(color: Colors.white70, fontSize: 13)),
          const SizedBox(height: 4),
          Text(value.isEmpty ? '-' : value, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }

  Widget _wineImage(String path) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: _buildImage(path),
      ),
    );
  }

  Widget _buildImage(String path, {bool fullScreen = false}) {
    final double width = fullScreen ? MediaQueryData.fromWindow(WidgetsBinding.instance.window).size.width * 0.9 : 120;
    final double height = fullScreen ? MediaQueryData.fromWindow(WidgetsBinding.instance.window).size.height * 0.7 : 160;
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
          child: const Icon(Icons.broken_image, color: Colors.white),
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
          child: const Icon(Icons.broken_image, color: Colors.white),
        ),
      );
    }
  }
}