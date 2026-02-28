import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 主题和偏好设置管理
class SettingsProvider extends ChangeNotifier {
  // 主题模式
  ThemeMode _themeMode = ThemeMode.light;
  ThemeMode get themeMode => _themeMode;
  bool get isDark => _themeMode == ThemeMode.dark;

  // 温度单位: true = 摄氏度, false = 华氏度
  bool _useCelsius = true;
  bool get useCelsius => _useCelsius;

  // 风速单位: true = km/h, false = mph
  bool _useKmh = true;
  bool get useKmh => _useKmh;

  /// 初始化，从本地存储加载设置
  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    _themeMode = (prefs.getBool('isDark') ?? false)
        ? ThemeMode.dark
        : ThemeMode.light;
    _useCelsius = prefs.getBool('useCelsius') ?? true;
    _useKmh = prefs.getBool('useKmh') ?? true;
    notifyListeners();
  }

  /// 切换主题
  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isDark', mode == ThemeMode.dark);
    notifyListeners();
  }

  /// 切换温度单位
  Future<void> setUseCelsius(bool value) async {
    _useCelsius = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('useCelsius', value);
    notifyListeners();
  }

  /// 切换风速单位
  Future<void> setUseKmh(bool value) async {
    _useKmh = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('useKmh', value);
    notifyListeners();
  }

  /// 温度转换：API 返回的是摄氏度，按需转换
  String formatTemp(String tempStr) {
    final temp = double.tryParse(tempStr) ?? 0;
    if (_useCelsius) {
      return '${temp.round()}°';
    } else {
      final f = temp * 9 / 5 + 32;
      return '${f.round()}°';
    }
  }

  /// 风速转换：API 返回的是 km/h
  String formatWindSpeed(String speedStr) {
    final speed = double.tryParse(speedStr) ?? 0;
    if (_useKmh) {
      return '${speed.round()} km/h';
    } else {
      final mph = speed * 0.621371;
      return '${mph.round()} mph';
    }
  }
}
