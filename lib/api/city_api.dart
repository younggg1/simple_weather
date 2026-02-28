import 'dart:convert';
import 'package:http/http.dart' as http;
import '../model/city_model.dart';

/// 城市查询 API
class CityApi {
  static const String _baseUrl = 'https://pe6hexvux2.re.qweatherapi.com';
  static const String _apiKey = '65e737a4bc11457994029b46ac6d703e';

  /// 获取热门城市列表
  static Future<CityResponse> getTopCities({int number = 5}) async {
    final url = Uri.parse('$_baseUrl/geo/v2/city/top?number=$number&range=cn');
    final response = await http.get(url, headers: {'X-QW-Api-Key': _apiKey});

    if (response.statusCode == 200) {
      final json = jsonDecode(response.body) as Map<String, dynamic>;
      return CityResponse.fromJson(json);
    } else {
      throw Exception('获取城市列表失败: ${response.statusCode}');
    }
  }

  /// 搜索城市
  static Future<List<CityModel>> searchCity(String keyword) async {
    final url = Uri.parse(
      '$_baseUrl/geo/v2/city/lookup?location=$keyword&range=cn',
    );
    final response = await http.get(url, headers: {'X-QW-Api-Key': _apiKey});

    if (response.statusCode == 200) {
      final json = jsonDecode(response.body) as Map<String, dynamic>;
      if (json['code'] == '200' && json['location'] != null) {
        return (json['location'] as List<dynamic>)
            .map((e) => CityModel.fromJson(e as Map<String, dynamic>))
            .toList();
      }
      return [];
    } else {
      throw Exception('搜索城市失败: ${response.statusCode}');
    }
  }
}
