/// 分钟级降水数据模型
class MinutelyData {
  final String fxTime;
  final String precip;
  final String type;

  MinutelyData({
    required this.fxTime,
    required this.precip,
    required this.type,
  });

  factory MinutelyData.fromJson(Map<String, dynamic> json) {
    return MinutelyData(
      fxTime: json['fxTime'] ?? '',
      precip: json['precip'] ?? '0.0',
      type: json['type'] ?? '',
    );
  }
}

/// 分钟级降水 API 响应
class MinutelyResponse {
  final String code;
  final String updateTime;
  final String summary;
  final List<MinutelyData> minutely;

  MinutelyResponse({
    required this.code,
    required this.updateTime,
    required this.summary,
    required this.minutely,
  });

  factory MinutelyResponse.fromJson(Map<String, dynamic> json) {
    return MinutelyResponse(
      code: json['code'] ?? '',
      updateTime: json['updateTime'] ?? '',
      summary: json['summary'] ?? '',
      minutely:
          (json['minutely'] as List<dynamic>?)
              ?.map((e) => MinutelyData.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }
}
