import 'package:flutter/material.dart';

// Dark mode constants
const kBackgroundColorDark = Color(0xFF181818);
const kCardColorDark = Color(0xFF2C2C2C);
const kInputFillColorDark = Color(0xFF353535);
const kDialogColorDark = Color(0xFF232323);
const kBorderColorDark = Color(0xFF444444);
const kFocusedBorderColorDark = Color(0xFF888888);
const kWhite70Dark = Colors.white70;
const kWhiteDark = Colors.white;
const kWhite54Dark = Colors.white54;

// Light mode constants (Material Design 3 inspired)
const kBackgroundColorLight = Color(0xFFF0F1F3); // Slightly darker light gray
const kCardColorLight = Color(0xFFFFFFFF); // Pure white
const kInputFillColorLight = Color(0xFFF5F7FA); // Subtle blue-gray
const kDialogColorLight = Color(0xFFFFFFFF); // Pure white
const kBorderColorLight = Color(0xFFE0E0E0); // Soft gray
const kFocusedBorderColorLight = Color(0xFF1976D2); // Material blue
const kWhite70Light = Color(0xFF212121); // Dark gray for text
const kWhiteLight = Color(0xFF1A1A1A); // Even darker gray for main text
const kWhite54Light = Color(0xFF424242); // Medium gray for secondary text

// Shared accent colors
const kRedAccent = Color(0xFFD32F2F); // Neutral red used for accents
const kPinkAccent = Colors.pinkAccent;

// Helper to get the right color depending on brightness
class AppColors {
	static bool isDark(BuildContext context) => Theme.of(context).brightness == Brightness.dark;

	static Color background(BuildContext context) => isDark(context) ? kBackgroundColorDark : kBackgroundColorLight;
	static Color card(BuildContext context) => isDark(context) ? kCardColorDark : kCardColorLight;
	static Color inputFill(BuildContext context) => isDark(context) ? kInputFillColorDark : kInputFillColorLight;
	static Color dialog(BuildContext context) => isDark(context) ? kDialogColorDark : kDialogColorLight;
	static Color border(BuildContext context) => isDark(context) ? kBorderColorDark : kBorderColorLight;
	static Color focusedBorder(BuildContext context) => isDark(context) ? kFocusedBorderColorDark : kFocusedBorderColorLight;
	static Color white70(BuildContext context) => isDark(context) ? kWhite70Dark : kWhite70Light;
	static Color white(BuildContext context) => isDark(context) ? kWhiteDark : kWhiteLight;
	static Color white54(BuildContext context) => isDark(context) ? kWhite54Dark : kWhite54Light;
}
