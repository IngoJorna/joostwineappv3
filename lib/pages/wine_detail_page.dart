import 'package:flutter/material.dart';
import 'dart:io';
import '../db/wine_database.dart';
import 'add_wine_page.dart';
import 'full_screen_image_page.dart';

class WineDetailPage extends StatelessWidget {

  void _showError(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }
  final Wine wine;
  const WineDetailPage({super.key, required this.wine});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF181818),
      body: Center(
        child: Stack(
          children: [
            SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 60.0),
                child: Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFF2C2C2C),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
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
                          Expanded(
                            child: Text(
                              wine.name,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 28,
                                fontWeight: FontWeight.bold,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.edit, color: Colors.white),
                            tooltip: 'Edit Wine',
                            onPressed: () async {
                              try {
                                await Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (context) => AddWinePage(
                                      userId: wine.userId,
                                      onWineAdded: () {},
                                      wineToEdit: wine,
                                    ),
                                  ),
                                );
                              } catch (e) {
                                _showError(context, 'Failed to open edit page.');
                              }
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      if ((wine.imageFront != null && wine.imageFront!.isNotEmpty) || (wine.imageBack != null && wine.imageBack!.isNotEmpty))
                        Center(
                          child: SizedBox(
                            height: 180,
                            child: LayoutBuilder(
                              builder: (context, constraints) {
                                return ConstrainedBox(
                                  constraints: const BoxConstraints(maxHeight: 180),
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
                          '${wine.year}  •  ${wine.kind}',
                          style: const TextStyle(color: Colors.white70, fontSize: 18, fontWeight: FontWeight.w600, letterSpacing: 1.1),
                          textAlign: TextAlign.center,
                        ),
                      ),
                      const SizedBox(height: 24),
                      Divider(color: Colors.white12, thickness: 1),
                      const SizedBox(height: 24),
                      Row(
                        children: [
                          Expanded(child: _detailTile('Type', wine.type, large: true)),
                          const SizedBox(width: 16),
                          Expanded(child: _detailTile('Winery', wine.winery, large: true)),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(child: _detailTile('Grape', wine.grape, large: true)),
                          const SizedBox(width: 16),
                          Expanded(child: _detailTile('Region', wine.region, large: true)),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(child: _detailTile('Country', wine.country, large: true)),
                          const SizedBox(width: 16),
                          Expanded(child: _detailTile('Storage', wine.storage, large: true)),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(child: _detailTile('Amount', wine.amount.toString(), large: true)),
                          const SizedBox(width: 16),
                          Expanded(child: _detailTile('Price', '€${wine.price.toStringAsFixed(2)}', large: true)),
                        ],
                      ),
                      const SizedBox(height: 16),
                      _detailTile('Comment', wine.comment, large: true),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _swipeableImages(List<String> imagePaths) {
    final pageController = PageController();
    int currentPage = 0;
    return StatefulBuilder(
      builder: (context, setState) {
        return SizedBox(
          height: 180,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Expanded(
                child: PageView.builder(
                  controller: pageController,
                  itemCount: imagePaths.length,
                  onPageChanged: (index) => setState(() => currentPage = index),
                  itemBuilder: (context, index) {
                    final path = imagePaths[index];
                    return GestureDetector(
                      onTap: () async {
                        try {
                          await Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => FullScreenImagePage(
                                imagePaths: imagePaths,
                                initialIndex: index,
                              ),
                            ),
                          );
                        } catch (e) {
                          _showError(context, 'Failed to open image.');
                        }
                      },
                      child: _wineImage(path, large: true),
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
                    color: i == currentPage ? Colors.white : Colors.white.withOpacity(0.4),
                    border: Border.all(color: Colors.white24, width: 1),
                  ),
                )),
              ),
            ],
          ),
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