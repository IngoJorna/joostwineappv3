import 'package:flutter/material.dart';
import 'package:multi_select_flutter/multi_select_flutter.dart';
import '../../core/constants/color_constants.dart';

class WineListSearchBar extends StatelessWidget {
  final String searchQuery;
  final ValueChanged<String> onSearchChanged;
  final VoidCallback onFilterPressed;
  final bool isFilterActive;

  const WineListSearchBar({
    Key? key,
    required this.searchQuery,
    required this.onSearchChanged,
    required this.onFilterPressed,
    required this.isFilterActive,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    double maxWidth = 500;
    return Center(
      child: SizedBox(
        width: MediaQuery.of(context).size.width < maxWidth ? MediaQuery.of(context).size.width : maxWidth,
        child: Row(
          children: [
            const SizedBox(width: 20),
            Expanded(
              child: TextField(
                decoration: InputDecoration(
                  hintText: 'Search anything...',
                  prefixIcon: Icon(Icons.search, color: AppColors.white70(context)),
                  filled: true,
                  fillColor: AppColors.inputFill(context),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(20),
                    borderSide: BorderSide(color: AppColors.border(context), width: 1),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(20),
                    borderSide: BorderSide(color: AppColors.border(context), width: 1),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(20),
                    borderSide: BorderSide(color: AppColors.focusedBorder(context), width: 1.5),
                  ),
                  hintStyle: TextStyle(color: AppColors.white70(context)),
                ),
                style: TextStyle(color: AppColors.white(context)),
                onChanged: onSearchChanged,
              ),
            ),
            const SizedBox(width: 8),
            Material(
              color: Colors.transparent,
              child: Stack(
                children: [
                  IconButton(
                    icon: Icon(Icons.filter_list, color: AppColors.white70(context)),
                    tooltip: 'Filter',
                    onPressed: onFilterPressed,
                  ),
                  if (isFilterActive)
                    Positioned(
                      right: 8,
                      top: 8,
                      child: Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          color: Colors.red,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
