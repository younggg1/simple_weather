import 'dart:convert';
import 'package:http/http.dart' as http;
import '../model/weather_model.dart';

/// 天气查询 API
class WeatherApi {
  static const String _baseUrl = 'https://pe6hexvux2.re.qweatherapi.com';
  static const String _apiKey = '65e737a4bc11457994029b46ac6d703e';

  /// 获取3天天气预报
  static Future<WeatherResponse> getWeather3d(String locationId) async {
    final url = Uri.parse('$_baseUrl/v7/weather/3d?location=$locationId');
    final response = await http.get(url, headers: {'X-QW-Api-Key': _apiKey});

    if (response.statusCode == 200) {
      final json = jsonDecode(response.body) as Map<String, dynamic>;
      return WeatherResponse.fromJson(json);
    } else {
      throw Exception('获取天气数据失败: ${response.statusCode}');
    }
  }
}
