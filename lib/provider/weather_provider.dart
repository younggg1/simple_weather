import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../api/weahter_api.dart';
import '../api/summary_api.dart';
import '../model/city_model.dart';
import '../model/weather_model.dart';
import '../model/minutely_model.dart';

/// 天气状态管理
class WeatherProvider extends ChangeNotifier {
  // 当前选中的城市
  CityModel? _currentCity;
  CityModel? get currentCity => _currentCity;

  // 天气数据
  WeatherResponse? _weatherData;
  WeatherResponse? get weatherData => _weatherData;

  // 分钟级降水数据
  MinutelyResponse? _minutelyData;
  MinutelyResponse? get minutelyData => _minutelyData;

  // 已保存的城市列表
  List<CityModel> _savedCities = [];
  List<CityModel> get savedCities => _savedCities;

  // 每个城市对应的天气数据缓存
  final Map<String, WeatherResponse> _cityWeatherCache = {};
  Map<String, WeatherResponse> get cityWeatherCache => _cityWeatherCache;

  // 加载状态
  bool _isLoading = false;
  bool get isLoading => _isLoading;

  // 错误信息
  String? _errorMsg;
  String? get errorMsg => _errorMsg;

  /// 初始化：加载保存的城市，加载默认天气
  Future<void> init() async {
    await _loadSavedCities();
    if (_savedCities.isNotEmpty) {
      _currentCity = _savedCities.first;
      await refreshWeather();
    } else {
      // 默认加载北京
      _currentCity = CityModel(
        name: '北京',
        id: '101010100',
        lat: '39.90499',
        lon: '116.40529',
        adm2: '北京',
        adm1: '北京市',
        country: '中国',
      );
      _savedCities.add(_currentCity!);
      await _saveCities();
      await refreshWeather();
    }
  }

  /// 切换当前城市
  Future<void> selectCity(CityModel city) async {
    _currentCity = city;
    notifyListeners();
    await refreshWeather();
  }

  /// 刷新天气数据
  Future<void> refreshWeather() async {
    if (_currentCity == null) return;

    _isLoading = true;
    _errorMsg = null;
    notifyListeners();

    try {
      // 获取天气数据
      _weatherData = await WeatherApi.getWeather15d(_currentCity!.id);
      _cityWeatherCache[_currentCity!.id] = _weatherData!;

      // 获取分钟级降水
      final location = '${_currentCity!.lon},${_currentCity!.lat}';
      try {
        _minutelyData = await SummaryApi.getMinutely(location);
      } catch (e) {
        // 分钟级降水可能不支持所有地区，不影响主流程
        _minutelyData = null;
      }
    } catch (e) {
      _errorMsg = e.toString();
    }

    _isLoading = false;
    notifyListeners();
  }

  /// 添加城市
  Future<void> addCity(CityModel city) async {
    // 避免重复添加
    if (_savedCities.any((c) => c.id == city.id)) return;
    _savedCities.add(city);
    await _saveCities();

    // 获取该城市的天气数据
    try {
      final weather = await WeatherApi.getWeather15d(city.id);
      _cityWeatherCache[city.id] = weather;
    } catch (e) {
      // 忽略
    }

    notifyListeners();
  }

  /// 删除城市
  Future<void> removeCity(String cityId) async {
    _savedCities.removeWhere((c) => c.id == cityId);
    _cityWeatherCache.remove(cityId);
    await _saveCities();

    // 如果删除的是当前城市，切换到第一个
    if (_currentCity?.id == cityId && _savedCities.isNotEmpty) {
      _currentCity = _savedCities.first;
      await refreshWeather();
    }
    notifyListeners();
  }

  /// 加载所有保存城市的天气
  Future<void> loadAllCityWeather() async {
    for (final city in _savedCities) {
      if (!_cityWeatherCache.containsKey(city.id)) {
        try {
          final weather = await WeatherApi.getWeather15d(city.id);
          _cityWeatherCache[city.id] = weather;
        } catch (e) {
          // 忽略单个城市的错误
        }
      }
    }
    notifyListeners();
  }

  // ============ 本地存储 ============

  Future<void> _loadSavedCities() async {
    final prefs = await SharedPreferences.getInstance();
    final citiesJson = prefs.getString('saved_cities');
    if (citiesJson != null) {
      final List<dynamic> list = jsonDecode(citiesJson);
      _savedCities = list
          .map((e) => CityModel.fromJson(e as Map<String, dynamic>))
          .toList();
    }
  }

  Future<void> _saveCities() async {
    final prefs = await SharedPreferences.getInstance();
    final citiesJson = jsonEncode(_savedCities.map((c) => c.toJson()).toList());
    await prefs.setString('saved_cities', citiesJson);
  }
}
