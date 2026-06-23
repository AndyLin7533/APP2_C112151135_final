import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/app_colors.dart';

class ThemeProvider extends ChangeNotifier {
  static const _keyDarkMode = 'darkMode';
  static const _keyPrimaryColor = 'primaryColor';
  static const _keyAvailableColors = 'availableColors';
  static const _keyFontSizeIndex = 'fontSizeIndex';
  static const maxColors = 20;

  // 字體縮放：0=小(1.0)、1=中(1.18)、2=大(1.36)
  static const List<double> fontScales = [1.0, 1.18, 1.36];

  bool _isDarkMode = false;
  Color _primaryColor = AppColors.primary;
  List<Color> _availableColors = [];
  int _fontSizeIndex = 0;

  bool get isDarkMode => _isDarkMode;
  Color get primaryColor => _primaryColor;
  List<Color> get availableColors => List.unmodifiable(_availableColors);
  bool get canAddColor => _availableColors.length < maxColors;
  int get colorCount => _availableColors.length;
  int get fontSizeIndex => _fontSizeIndex;
  double get fontScale => fontScales[_fontSizeIndex];

  ThemeData get lightTheme => _buildTheme(Brightness.light);
  ThemeData get darkTheme => _buildTheme(Brightness.dark);

  ThemeData _buildTheme(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    return ThemeData(
      colorScheme: ColorScheme.fromSeed(
        seedColor: _primaryColor,
        brightness: brightness,
      ),
      useMaterial3: true,
      scaffoldBackgroundColor:
          isDark ? AppColors.darkBackground : AppColors.background,
      cardTheme: CardThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        elevation: 2,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: _primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
    );
  }

  Future<void> loadPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    _isDarkMode = prefs.getBool(_keyDarkMode) ?? false;
    final colorValue =
        prefs.getInt(_keyPrimaryColor) ?? AppColors.primary.toARGB32();
    _primaryColor = Color(colorValue);

    final saved = prefs.getStringList(_keyAvailableColors);
    if (saved == null || saved.isEmpty) {
      _availableColors = List.of(AppColors.themeSwatches);
      await _saveAvailableColors();
    } else {
      _availableColors = saved.map((s) => Color(int.parse(s))).toList();
    }

    // 確保使用中顏色一定在清單內且排第一
    final activeARGB = _primaryColor.toARGB32();
    _availableColors.removeWhere((c) => c.toARGB32() == activeARGB);
    _availableColors.insert(0, _primaryColor);
    await _saveAvailableColors();

    _fontSizeIndex = (prefs.getInt(_keyFontSizeIndex) ?? 0).clamp(0, 2);

    notifyListeners();
  }

  Future<void> setDarkMode(bool value) async {
    _isDarkMode = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyDarkMode, value);
    notifyListeners();
  }

  Future<void> setPrimaryColor(Color color) async {
    _primaryColor = color;
    // 移到最前面（記錄使用順序）
    _availableColors.removeWhere((c) => c.toARGB32() == color.toARGB32());
    _availableColors.insert(0, color);
    await _saveAvailableColors();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_keyPrimaryColor, color.toARGB32());
    notifyListeners();
  }

  Future<void> addColor(Color color) async {
    if (!canAddColor) return;
    final exists =
        _availableColors.any((c) => c.toARGB32() == color.toARGB32());
    if (!exists) {
      _availableColors.insert(0, color);
      await _saveAvailableColors();
    }
    await setPrimaryColor(color);
  }

  Future<void> removeColor(Color color) async {
    if (_primaryColor.toARGB32() == color.toARGB32()) return;
    _availableColors.removeWhere((c) => c.toARGB32() == color.toARGB32());
    await _saveAvailableColors();
    notifyListeners();
  }

  Future<void> setFontSizeIndex(int index) async {
    _fontSizeIndex = index.clamp(0, 2);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_keyFontSizeIndex, _fontSizeIndex);
    notifyListeners();
  }

  Future<void> _saveAvailableColors() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      _keyAvailableColors,
      _availableColors.map((c) => c.toARGB32().toString()).toList(),
    );
  }
}
