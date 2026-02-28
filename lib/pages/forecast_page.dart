import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../provider/weather_provider.dart';
import '../provider/settings_provider.dart';
import '../service/app_theme.dart';
import '../service/weather_icon_helper.dart';
import '../model/weather_model.dart';

/// 天气预报详情页（对应原型图的30天预报页）
class ForecastPage extends StatefulWidget {
  const ForecastPage({super.key});

  @override
  State<ForecastPage> createState() => _ForecastPageState();
}

class _ForecastPageState extends State<ForecastPage> {
  // 控制哪些天气项展开了详情
  final Set<int> _expandedItems = {0}; // 默认展开第一项

  @override
  Widget build(BuildContext context) {
    final wp = context.watch<WeatherProvider>();
    final sp = context.watch<SettingsProvider>();
    final dailyList = wp.weatherData?.daily ?? [];
    final city = wp.currentCity;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // 顶部导航
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: Icon(
                      Icons.arrow_back,
                      color: context.primaryTextColor,
                    ),
                  ),
                  Expanded(
                    child: Column(
                      children: [
                        Text(
                          '天气预报',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: context.primaryTextColor,
                          ),
                        ),
                        if (city != null)
                          Text(
                            '${city.adm1}，${city.name}',
                            style: TextStyle(
                              fontSize: 12,
                              color: context.accentColor,
                            ),
                          ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () {},
                    icon: Icon(Icons.search, color: context.primaryTextColor),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),

            // 内容
            Expanded(
              child: dailyList.isEmpty
                  ? const Center(child: CircularProgressIndicator())
                  : ListView(
                      padding: const EdgeInsets.all(16),
                      children: [
                        // 今日详情卡片
                        if (dailyList.isNotEmpty)
                          _buildTodayCard(context, dailyList.first, sp),

                        const SizedBox(height: 20),

                        // 未来天气标题
                        Text(
                          '未来天气',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: context.primaryTextColor,
                          ),
                        ),
                        const SizedBox(height: 12),

                        // 天气列表
                        ...List.generate(dailyList.length, (index) {
                          return _buildForecastItem(
                            context,
                            dailyList[index],
                            sp,
                            index,
                          );
                        }),

                        const SizedBox(height: 24),

                        // 数据来源
                        _buildDataSource(context),

                        const SizedBox(height: 16),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }

  /// 今日详情卡片
  Widget _buildTodayCard(
    BuildContext context,
    DailyWeather today,
    SettingsProvider sp,
  ) {
    String dateStr;
    try {
      final dt = DateTime.parse(today.fxDate);
      dateStr = DateFormat('MMM dd, yyyy', 'zh_CN').format(dt);
    } catch (_) {
      dateStr = today.fxDate;
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: context.isDark
              ? [const Color(0xFF2D1B69), const Color(0xFF1A1B2E)]
              : [const Color(0xFFEEF2FF), const Color(0xFFE0E7FF)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: context.cardBorderColor, width: 0.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 今日标签
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '今日',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: context.accentColor,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    dateStr,
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: context.primaryTextColor,
                    ),
                  ),
                ],
              ),
              Icon(
                WeatherIconHelper.getIconByText(today.textDay),
                size: 40,
                color: context.accentColor,
              ),
            ],
          ),
          const SizedBox(height: 12),
          // 日出日落
          Row(
            children: [
              Icon(Icons.wb_twilight, size: 14, color: context.subtitleColor),
              const SizedBox(width: 4),
              Text(
                '日出: ${today.sunrise}',
                style: TextStyle(
                  fontSize: 13,
                  color: context.secondaryTextColor,
                ),
              ),
              const SizedBox(width: 20),
              Icon(
                Icons.nightlight_outlined,
                size: 14,
                color: context.subtitleColor,
              ),
              const SizedBox(width: 4),
              Text(
                '日落: ${today.sunset}',
                style: TextStyle(
                  fontSize: 13,
                  color: context.secondaryTextColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Divider(color: context.cardBorderColor),
          const SizedBox(height: 12),
          // 温度 + 天气文字 + 紫外线
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  RichText(
                    text: TextSpan(
                      children: [
                        TextSpan(
                          text: sp.formatTemp(today.tempMax),
                          style: TextStyle(
                            fontSize: 36,
                            fontWeight: FontWeight.bold,
                            color: context.primaryTextColor,
                          ),
                        ),
                        TextSpan(
                          text: '/${sp.formatTemp(today.tempMin)}',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w300,
                            color: context.subtitleColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    today.textDay,
                    style: TextStyle(
                      fontSize: 14,
                      color: context.secondaryTextColor,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: context.accentColor,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '紫外线指数 ${today.uvIndex}',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// 天气预报列表项（可展开）
  Widget _buildForecastItem(
    BuildContext context,
    DailyWeather day,
    SettingsProvider sp,
    int index,
  ) {
    final isExpanded = _expandedItems.contains(index);
    String dateStr;
    try {
      final dt = DateTime.parse(day.fxDate);
      dateStr = DateFormat('MM月dd日').format(dt);
    } catch (_) {
      dateStr = day.fxDate;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: context.cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: context.cardBorderColor, width: 0.5),
      ),
      child: Column(
        children: [
          // 头部：点击展开/收起
          InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: () {
              setState(() {
                if (isExpanded) {
                  _expandedItems.remove(index);
                } else {
                  _expandedItems.add(index);
                }
              });
            },
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  // 天气图标
                  Column(
                    children: [
                      Icon(
                        WeatherIconHelper.getIconByText(day.textDay),
                        size: 28,
                        color: context.accentColor,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        dateStr,
                        style: TextStyle(
                          fontSize: 11,
                          color: context.subtitleColor,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(width: 16),
                  // 温度 + 天气
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${sp.formatTemp(day.tempMax)} / ${sp.formatTemp(day.tempMin)}',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: context.primaryTextColor,
                          ),
                        ),
                        Text(
                          day.textDay,
                          style: TextStyle(
                            fontSize: 13,
                            color: context.subtitleColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                  // 展开/收起图标
                  AnimatedRotation(
                    turns: isExpanded ? 0 : 0,
                    duration: const Duration(milliseconds: 200),
                    child: Icon(
                      isExpanded
                          ? Icons.keyboard_arrow_up
                          : Icons.keyboard_arrow_down,
                      color: context.subtitleColor,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // 展开详情
          AnimatedCrossFade(
            firstChild: const SizedBox.shrink(),
            secondChild: _buildExpandedDetail(context, day, sp),
            crossFadeState: isExpanded
                ? CrossFadeState.showSecond
                : CrossFadeState.showFirst,
            duration: const Duration(milliseconds: 300),
          ),
        ],
      ),
    );
  }

  /// 展开后的详情内容
  Widget _buildExpandedDetail(
    BuildContext context,
    DailyWeather day,
    SettingsProvider sp,
  ) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Column(
        children: [
          Divider(color: context.cardBorderColor),
          const SizedBox(height: 8),
          // 详情网格
          Row(
            children: [
              Expanded(
                child: _buildDetailItem(
                  context,
                  label: '风速',
                  value:
                      '▲ ${sp.formatWindSpeed(day.windSpeedDay)} ${day.windDirDay}',
                  icon: Icons.air,
                  color: context.accentColor,
                ),
              ),
              Expanded(
                child: _buildDetailItem(
                  context,
                  label: '降水量',
                  value: '● ${day.precip} mm',
                  icon: Icons.water_drop,
                  color: context.accentColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildDetailItem(
                  context,
                  label: '紫外线指数',
                  value: '☀ ${day.uvIndex} (${_getUvLevel(day.uvIndex)})',
                  icon: Icons.wb_sunny_outlined,
                  color: context.accentColor,
                ),
              ),
              Expanded(
                child: _buildDetailItem(
                  context,
                  label: '云量',
                  value: '● ${day.cloud}%',
                  icon: Icons.cloud_outlined,
                  color: context.accentColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // 月相信息
          Row(
            children: [
              Icon(
                Icons.nightlight_round,
                size: 14,
                color: context.subtitleColor,
              ),
              const SizedBox(width: 6),
              Text(
                day.moonPhase,
                style: TextStyle(
                  fontSize: 13,
                  color: context.secondaryTextColor,
                ),
              ),
              const Spacer(),
              Text(
                '升: ${day.moonrise}  落: ${day.moonset}',
                style: TextStyle(fontSize: 12, color: context.subtitleColor),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// 详情项
  Widget _buildDetailItem(
    BuildContext context, {
    required String label,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: color,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(fontSize: 13, color: context.primaryTextColor),
        ),
      ],
    );
  }

  /// 数据来源
  Widget _buildDataSource(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: context.cardBorderColor, width: 0.5),
      ),
      child: Column(
        children: [
          Text(
            '数据来源',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: context.primaryTextColor,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '天气数据由 QWeather API(和风天气) 提供。',
            style: TextStyle(fontSize: 12, color: context.subtitleColor),
          ),
          Text(
            '信息每小时更新。',
            style: TextStyle(fontSize: 12, color: context.subtitleColor),
          ),
        ],
      ),
    );
  }

  String _getUvLevel(String uvStr) {
    final uv = int.tryParse(uvStr) ?? 0;
    if (uv <= 2) return '低';
    if (uv <= 5) return '中等';
    if (uv <= 7) return '高';
    if (uv <= 10) return '很高';
    return '极高';
  }
}
