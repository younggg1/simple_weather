import 'dart:convert';
import 'package:http/http.dart' as http;
import '../model/weather_model.dart';

/// 天气查询 API
class WeatherApi {
  static const String _baseUrl = '你的请求地址';
  static const String _apiKey = '你的apiKey';

  /// 获取7天天气预报
  static Future<WeatherResponse> getWeather15d(String locationId) async {
    final url = Uri.parse('$_baseUrl/v7/weather/15d?location=$locationId');
    final response = await http.get(url, headers: {'X-QW-Api-Key': _apiKey});

    if (response.statusCode == 200) {
      final json = jsonDecode(response.body) as Map<String, dynamic>;
      return WeatherResponse.fromJson(json);
    } else {
      throw Exception('获取天气数据失败: ${response.statusCode}');
    }
  }
}
