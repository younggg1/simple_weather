/// 每日天气数据模型
class DailyWeather {
  final String fxDate;
  final String sunrise;
  final String sunset;
  final String moonrise;
  final String moonset;
  final String moonPhase;
  final String tempMax;
  final String tempMin;
  final String iconDay;
  final String textDay;
  final String iconNight;
  final String textNight;
  final String windDirDay;
  final String windScaleDay;
  final String windSpeedDay;
  final String windDirNight;
  final String windScaleNight;
  final String windSpeedNight;
  final String humidity;
  final String precip;
  final String pressure;
  final String vis;
  final String cloud;
  final String uvIndex;

  DailyWeather({
    required this.fxDate,
    required this.sunrise,
    required this.sunset,
    required this.moonrise,
    required this.moonset,
    required this.moonPhase,
    required this.tempMax,
    required this.tempMin,
    required this.iconDay,
    required this.textDay,
    required this.iconNight,
    required this.textNight,
    required this.windDirDay,
    required this.windScaleDay,
    required this.windSpeedDay,
    required this.windDirNight,
    required this.windScaleNight,
    required this.windSpeedNight,
    required this.humidity,
    required this.precip,
    required this.pressure,
    required this.vis,
    required this.cloud,
    required this.uvIndex,
  });

  factory DailyWeather.fromJson(Map<String, dynamic> json) {
    return DailyWeather(
      fxDate: json['fxDate'] ?? '',
      sunrise: json['sunrise'] ?? '',
      sunset: json['sunset'] ?? '',
      moonrise: json['moonrise'] ?? '',
      moonset: json['moonset'] ?? '',
      moonPhase: json['moonPhase'] ?? '',
      tempMax: json['tempMax'] ?? '0',
      tempMin: json['tempMin'] ?? '0',
      iconDay: json['iconDay'] ?? '999',
      textDay: json['textDay'] ?? '',
      iconNight: json['iconNight'] ?? '999',
      textNight: json['textNight'] ?? '',
      windDirDay: json['windDirDay'] ?? '',
      windScaleDay: json['windScaleDay'] ?? '',
      windSpeedDay: json['windSpeedDay'] ?? '0',
      windDirNight: json['windDirNight'] ?? '',
      windScaleNight: json['windScaleNight'] ?? '',
      windSpeedNight: json['windSpeedNight'] ?? '0',
      humidity: json['humidity'] ?? '0',
      precip: json['precip'] ?? '0.0',
      pressure: json['pressure'] ?? '0',
      vis: json['vis'] ?? '0',
      cloud: json['cloud'] ?? '0',
      uvIndex: json['uvIndex'] ?? '0',
    );
  }
}

/// 天气 API 响应
class WeatherResponse {
  final String code;
  final String updateTime;
  final List<DailyWeather> daily;

  WeatherResponse({
    required this.code,
    required this.updateTime,
    required this.daily,
  });

  factory WeatherResponse.fromJson(Map<String, dynamic> json) {
    return WeatherResponse(
      code: json['code'] ?? '',
      updateTime: json['updateTime'] ?? '',
      daily:
          (json['daily'] as List<dynamic>?)
              ?.map((e) => DailyWeather.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }
}
