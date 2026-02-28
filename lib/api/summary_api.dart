import 'dart:convert';
import 'package:http/http.dart' as http;
import '../model/minutely_model.dart';

/// 分钟级降水预报 API
class SummaryApi {
  static const String _baseUrl = '你的请求地址';
  static const String _apiKey = '你的apiKey';

  /// 获取分钟级降水预报
  /// [location] 格式: "经度,纬度" 例如 "116.41,39.92"
  static Future<MinutelyResponse> getMinutely(String location) async {
    final url = Uri.parse('$_baseUrl/v7/minutely/5m?location=$location');
    final response = await http.get(url, headers: {'X-QW-Api-Key': _apiKey});

    if (response.statusCode == 200) {
      final json = jsonDecode(response.body) as Map<String, dynamic>;
      return MinutelyResponse.fromJson(json);
    } else {
      throw Exception('获取降水预报失败: ${response.statusCode}');
    }
  }
}
