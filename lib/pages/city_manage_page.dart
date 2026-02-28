import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../provider/weather_provider.dart';
import '../provider/settings_provider.dart';
import '../service/app_theme.dart';
import '../service/weather_icon_helper.dart';
import '../model/city_model.dart';
import '../api/city_api.dart';

/// 城市管理页面
class CityManagePage extends StatefulWidget {
  const CityManagePage({super.key});

  @override
  State<CityManagePage> createState() => _CityManagePageState();
}

class _CityManagePageState extends State<CityManagePage> {
  final TextEditingController _searchController = TextEditingController();
  List<CityModel> _searchResults = [];
  bool _isSearching = false;
  bool _showSearchResults = false;

  @override
  void initState() {
    super.initState();
    // 加载所有城市天气
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<WeatherProvider>().loadAllCityWeather();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _onSearch(String keyword) async {
    if (keyword.trim().isEmpty) {
      setState(() {
        _searchResults = [];
        _showSearchResults = false;
      });
      return;
    }

    setState(() => _isSearching = true);
    try {
      final results = await CityApi.searchCity(keyword.trim());
      setState(() {
        _searchResults = results;
        _showSearchResults = true;
      });
    } catch (e) {
      if (!mounted) return;
      // ignore: use_build_context_synchronously
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('搜索失败: $e')));
    }
    setState(() => _isSearching = false);
  }

  @override
  Widget build(BuildContext context) {
    final wp = context.watch<WeatherProvider>();
    final sp = context.watch<SettingsProvider>();

    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 标题栏
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 16, 16, 0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '城市管理',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: context.primaryTextColor,
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pushNamed(context, '/settings'),
                    icon: Icon(
                      Icons.more_vert,
                      color: context.primaryTextColor,
                    ),
                  ),
                ],
              ),
            ),
            // 搜索栏
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 8),
              child: TextField(
                controller: _searchController,
                onSubmitted: _onSearch,
                style: TextStyle(color: context.primaryTextColor),
                decoration: InputDecoration(
                  hintText: '搜索城市...',
                  prefixIcon: Icon(Icons.search, color: context.subtitleColor),
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                          onPressed: () {
                            _searchController.clear();
                            setState(() {
                              _searchResults = [];
                              _showSearchResults = false;
                            });
                          },
                          icon: Icon(Icons.close, color: context.subtitleColor),
                        )
                      : null,
                ),
              ),
            ),

            // 搜索结果或城市列表
            Expanded(
              child: _showSearchResults
                  ? _buildSearchResults(wp)
                  : _buildCityList(wp, sp),
            ),

            // 添加城市按钮
            if (!_showSearchResults)
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
                child: SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      // 聚焦搜索框
                      FocusScope.of(context).requestFocus(FocusNode());
                      _searchController.clear();
                      setState(() => _showSearchResults = false);
                    },
                    icon: const Icon(Icons.add),
                    label: const Text('添加新城市', style: TextStyle(fontSize: 16)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: context.accentColor,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(28),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  /// 搜索结果列表
  Widget _buildSearchResults(WeatherProvider wp) {
    if (_isSearching) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_searchResults.isEmpty) {
      return Center(
        child: Text('未找到相关城市', style: TextStyle(color: context.subtitleColor)),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      itemCount: _searchResults.length,
      itemBuilder: (context, index) {
        final city = _searchResults[index];
        final isAdded = wp.savedCities.any((c) => c.id == city.id);

        return Container(
          margin: const EdgeInsets.only(bottom: 8),
          decoration: BoxDecoration(
            color: context.cardColor,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: context.cardBorderColor, width: 0.5),
          ),
          child: ListTile(
            leading: Icon(
              Icons.location_on,
              color: context.accentColor,
              size: 20,
            ),
            title: Text(
              city.name,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: context.primaryTextColor,
              ),
            ),
            subtitle: Text(
              '${city.adm1} · ${city.adm2}',
              style: TextStyle(fontSize: 12, color: context.subtitleColor),
            ),
            trailing: isAdded
                ? Icon(Icons.check_circle, color: context.accentColor)
                : IconButton(
                    onPressed: () async {
                      await wp.addCity(city);
                      if (!mounted) return;
                      // ignore: use_build_context_synchronously
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('已添加 ${city.name}')),
                      );
                      setState(() {});
                    },
                    icon: Icon(
                      Icons.add_circle_outline,
                      color: context.accentColor,
                    ),
                  ),
          ),
        );
      },
    );
  }

  /// 已保存的城市列表
  Widget _buildCityList(WeatherProvider wp, SettingsProvider sp) {
    if (wp.savedCities.isEmpty) {
      return Center(
        child: Text('还没有添加城市', style: TextStyle(color: context.subtitleColor)),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      itemCount: wp.savedCities.length,
      itemBuilder: (context, index) {
        final city = wp.savedCities[index];
        final weather = wp.cityWeatherCache[city.id];
        final today = weather?.daily.isNotEmpty == true
            ? weather!.daily.first
            : null;

        return Dismissible(
          key: Key(city.id),
          direction: wp.savedCities.length > 1
              ? DismissDirection.endToStart
              : DismissDirection.none,
          background: Container(
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.only(right: 24),
            margin: const EdgeInsets.only(bottom: 12),
            decoration: BoxDecoration(
              color: Colors.red.shade400,
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(Icons.delete, color: Colors.white),
          ),
          onDismissed: (_) => wp.removeCity(city.id),
          child: GestureDetector(
            onTap: () {
              wp.selectCity(city);
              Navigator.popUntil(context, (route) => route.isFirst);
            },
            child: _buildCityCard(context, city, today, sp),
          ),
        );
      },
    );
  }

  /// 城市卡片
  Widget _buildCityCard(
    BuildContext context,
    CityModel city,
    dynamic today,
    SettingsProvider sp,
  ) {
    final textDay = today?.textDay ?? '加载中';
    final isDark = context.isDark;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: WeatherIconHelper.getGradient(textDay, isDark),
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: context.cardBorderColor, width: 0.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.3 : 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // 左侧：城市名 + 天气描述
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.location_on,
                      size: 14,
                      color: context.accentColor,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      city.name,
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: context.primaryTextColor,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  textDay,
                  style: TextStyle(fontSize: 14, color: context.subtitleColor),
                ),
              ],
            ),
          ),
          // 右侧：温度 + 高低温
          if (today != null)
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  sp.formatTemp(today.tempMax),
                  style: TextStyle(
                    fontSize: 36,
                    fontWeight: FontWeight.w300,
                    color: context.primaryTextColor,
                  ),
                ),
                Text(
                  'H: ${sp.formatTemp(today.tempMax)} L: ${sp.formatTemp(today.tempMin)}',
                  style: TextStyle(fontSize: 12, color: context.subtitleColor),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
