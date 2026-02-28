/// 城市数据模型
class CityModel {
  final String name;
  final String id;
  final String lat;
  final String lon;
  final String adm2; // 上级行政区
  final String adm1; // 省份
  final String country;

  CityModel({
    required this.name,
    required this.id,
    required this.lat,
    required this.lon,
    required this.adm2,
    required this.adm1,
    required this.country,
  });

  /// 从 JSON 解析
  factory CityModel.fromJson(Map<String, dynamic> json) {
    return CityModel(
      name: json['name'] ?? '',
      id: json['id'] ?? '',
      lat: json['lat'] ?? '',
      lon: json['lon'] ?? '',
      adm2: json['adm2'] ?? '',
      adm1: json['adm1'] ?? '',
      country: json['country'] ?? '',
    );
  }

  /// 转为 JSON（用于本地存储）
  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'id': id,
      'lat': lat,
      'lon': lon,
      'adm2': adm2,
      'adm1': adm1,
      'country': country,
    };
  }
}

/// 城市 API 响应
class CityResponse {
  final String code;
  final List<CityModel> topCityList;

  CityResponse({required this.code, required this.topCityList});

  factory CityResponse.fromJson(Map<String, dynamic> json) {
    return CityResponse(
      code: json['code'] ?? '',
      topCityList:
          (json['topCityList'] as List<dynamic>?)
              ?.map((e) => CityModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }
}
