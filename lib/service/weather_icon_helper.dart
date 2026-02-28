import 'package:flutter/material.dart';

/// 根据和风天气的 icon code 返回对应的 Material Icon
class WeatherIconHelper {
  static IconData getIcon(String iconCode) {
    final code = int.tryParse(iconCode) ?? 999;

    // 晴天
    if (code == 100) return Icons.wb_sunny;
    if (code == 150) return Icons.nightlight_round;

    // 多云
    if (code == 101) return Icons.cloud;
    if (code == 102 || code == 103) return Icons.cloud_queue;
    if (code == 104) return Icons.cloud;
    if (code == 151 || code == 152 || code == 153) return Icons.nights_stay;

    // 雨
    if (code >= 300 && code <= 399) return Icons.grain;
    if (code >= 305 && code <= 312) return Icons.water_drop;
    if (code >= 313 && code <= 318) return Icons.thunderstorm;

    // 雪
    if (code >= 400 && code <= 499) return Icons.ac_unit;

    // 雾霾
    if (code >= 500 && code <= 599) return Icons.foggy;

    // 沙尘暴
    if (code >= 500 && code <= 515) return Icons.blur_on;

    return Icons.wb_sunny;
  }

  /// 根据天气文字返回对应 icon
  static IconData getIconByText(String text) {
    if (text.contains('晴')) return Icons.wb_sunny;
    if (text.contains('多云')) return Icons.cloud_queue;
    if (text.contains('阴')) return Icons.cloud;
    if (text.contains('雷')) return Icons.thunderstorm;
    if (text.contains('暴雨') || text.contains('大雨')) return Icons.water_drop;
    if (text.contains('雨')) return Icons.grain;
    if (text.contains('雪')) return Icons.ac_unit;
    if (text.contains('雾') || text.contains('霾')) return Icons.foggy;
    if (text.contains('风')) return Icons.air;
    return Icons.wb_sunny;
  }

  /// 获取天气对应的渐变色
  static List<Color> getGradient(String text, bool isDark) {
    if (isDark) {
      if (text.contains('晴')) {
        return [const Color(0xFF1A1B2E), const Color(0xFF2D1B69)];
      }
      if (text.contains('多云') || text.contains('阴')) {
        return [const Color(0xFF1A1B2E), const Color(0xFF2D3A4E)];
      }
      if (text.contains('雨')) {
        return [const Color(0xFF1A1B2E), const Color(0xFF1B3A5C)];
      }
      if (text.contains('雪')) {
        return [const Color(0xFF1A1B2E), const Color(0xFF2B3A5C)];
      }
      return [const Color(0xFF1A1B2E), const Color(0xFF2D1B69)];
    } else {
      if (text.contains('晴')) {
        return [const Color(0xFFE0F2FE), const Color(0xFFBAE6FD)];
      }
      if (text.contains('多云') || text.contains('阴')) {
        return [const Color(0xFFF1F5F9), const Color(0xFFE2E8F0)];
      }
      if (text.contains('雨')) {
        return [const Color(0xFFDBEAFE), const Color(0xFFBFDBFE)];
      }
      if (text.contains('雪')) {
        return [const Color(0xFFEDE9FE), const Color(0xFFDDD6FE)];
      }
      return [const Color(0xFFE0F2FE), const Color(0xFFBAE6FD)];
    }
  }
}

/// 根据天气 code 获取 Unicode 天气 emoji（用于城市管理卡片等）
String getWeatherEmoji(String text) {
  if (text.contains('晴')) return '☀️';
  if (text.contains('多云')) return '⛅';
  if (text.contains('阴')) return '☁️';
  if (text.contains('雷')) return '⛈️';
  if (text.contains('暴雨') || text.contains('大雨')) return '🌧️';
  if (text.contains('雨')) return '🌦️';
  if (text.contains('雪')) return '❄️';
  if (text.contains('雾') || text.contains('霾')) return '🌫️';
  return '🌤️';
}
