import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../provider/weather_provider.dart';
import '../provider/settings_provider.dart';
import '../service/app_theme.dart';
import '../service/weather_icon_helper.dart';
import '../model/weather_model.dart';

/// 主页 - 天气首页
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage>
    with SingleTickerProviderStateMixin {
  late AnimationController _animController;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final wp = context.watch<WeatherProvider>();
    final sp = context.watch<SettingsProvider>();

    return Scaffold(
      body: SafeArea(
        child: wp.isLoading && wp.weatherData == null
            ? const Center(child: CircularProgressIndicator())
            : RefreshIndicator(
                onRefresh: () => wp.refreshWeather(),
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  child: Column(
                    children: [
                      _buildHeader(context, wp, sp),
                      _buildSearchBar(context),

                      if (wp.weatherData != null &&
                          wp.weatherData!.daily.isNotEmpty)
                        ..._buildWeatherContent(context, wp, sp),
                      if (wp.errorMsg != null)
                        Padding(
                          padding: const EdgeInsets.all(24),
                          child: Text(
                            '加载失败: ${wp.errorMsg}',
                            style: TextStyle(color: Colors.red.shade400),
                          ),
                        ),
                      const SizedBox(height: 32),
                    ],
                  ),
                ),
              ),
      ),
    );
  }

  /// 顶部标题栏：城市名 + 更新时间 + 菜单/刷新按钮
  Widget _buildHeader(
    BuildContext context,
    WeatherProvider wp,
    SettingsProvider sp,
  ) {
    final updateTime = wp.weatherData?.updateTime ?? '';
    String formattedTime = '';
    if (updateTime.isNotEmpty) {
      try {
        final dt = DateTime.parse(updateTime);
        formattedTime = '最后更新: ${DateFormat('HH:mm').format(dt)}';
      } catch (_) {
        formattedTime = '';
      }
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // 左侧菜单按钮 → 跳转到城市管理
          IconButton(
            onPressed: () => Navigator.pushNamed(context, '/settings'),
            icon: Icon(Icons.menu, color: context.primaryTextColor),
          ),
          // 中间城市名和更新时间
          Expanded(
            child: Column(
              children: [
                Text(
                  wp.currentCity?.name ?? '加载中...',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: context.primaryTextColor,
                  ),
                ),
                if (formattedTime.isNotEmpty)
                  Text(
                    formattedTime,
                    style: TextStyle(
                      fontSize: 12,
                      color: context.subtitleColor,
                    ),
                  ),
              ],
            ),
          ),
          // 右侧刷新按钮
          IconButton(
            onPressed: wp.isLoading ? null : () => wp.refreshWeather(),
            icon: wp.isLoading
                ? SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: context.accentColor,
                    ),
                  )
                : Icon(Icons.refresh, color: context.primaryTextColor),
          ),
        ],
      ),
    );
  }

  /// 搜索栏
  Widget _buildSearchBar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
      child: GestureDetector(
        onTap: () => Navigator.pushNamed(context, '/cities'),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: context.cardColor,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: context.cardBorderColor, width: 0.5),
          ),
          child: Row(
            children: [
              Icon(Icons.search, color: context.subtitleColor, size: 20),
              const SizedBox(width: 8),
              Text(
                '搜索城市...',
                style: TextStyle(color: context.subtitleColor, fontSize: 14),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// 主体天气内容
  List<Widget> _buildWeatherContent(
    BuildContext context,
    WeatherProvider wp,
    SettingsProvider sp,
  ) {
    final today = wp.weatherData!.daily.first;

    return [
      // 天气图标 + 温度
      _buildMainWeather(context, today, sp),
      // 分钟级降水
      _buildMinutelyCard(context, wp),
      // 详情卡片网格
      _buildDetailCards(context, today, sp),
      // 3日天气预报
      _buildForecastSection(context, wp, sp),
    ];
  }

  /// 主天气展示：大图标 + 温度 + 天气描述 + 高低温
  Widget _buildMainWeather(
    BuildContext context,
    DailyWeather today,
    SettingsProvider sp,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 20),
      child: Column(
        children: [
          // 天气图标带动画
          AnimatedBuilder(
            animation: _animController,
            builder: (context, child) {
              return Transform.scale(
                scale: 1.0 + _animController.value * 0.05,
                child: Icon(
                  WeatherIconHelper.getIconByText(today.textDay),
                  size: 80,
                  color: context.accentColor,
                ),
              );
            },
          ),
          const SizedBox(height: 12),
          // 当前温度（取最高温作为当前温度的近似展示）
          Text(
            sp.formatTemp(today.tempMax),
            style: TextStyle(
              fontSize: 72,
              fontWeight: FontWeight.w300,
              color: context.primaryTextColor,
              height: 1,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            today.textDay,
            style: TextStyle(fontSize: 18, color: context.secondaryTextColor),
          ),
          const SizedBox(height: 4),
          Text(
            '最高: ${sp.formatTemp(today.tempMax)}  最低: ${sp.formatTemp(today.tempMin)}',
            style: TextStyle(fontSize: 14, color: context.subtitleColor),
          ),
        ],
      ),
    );
  }

  /// 分钟级降水卡片
  Widget _buildMinutelyCard(BuildContext context, WeatherProvider wp) {
    final minutelyData = wp.minutelyData;
    final summary = minutelyData?.summary ?? '未来2小时不会下雨，天气晴朗。';

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: context.cardColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: context.cardBorderColor, width: 0.5),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.water_drop_outlined,
                      size: 16,
                      color: context.accentColor,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '降水预测',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: context.accentColor,
                      ),
                    ),
                  ],
                ),
                Text(
                  '未来2小时',
                  style: TextStyle(fontSize: 12, color: context.subtitleColor),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              summary,
              style: TextStyle(fontSize: 14, color: context.primaryTextColor),
            ),
            const SizedBox(height: 12),
            // 降水量图表（简化为虚线表示）
            _buildPrecipChart(context, minutelyData?.minutely),
            const SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '现在',
                  style: TextStyle(fontSize: 11, color: context.subtitleColor),
                ),
                Text(
                  '60分钟',
                  style: TextStyle(fontSize: 11, color: context.subtitleColor),
                ),
                Text(
                  '120分钟',
                  style: TextStyle(fontSize: 11, color: context.subtitleColor),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// 降水量图表
  Widget _buildPrecipChart(BuildContext context, List<dynamic>? minutelyList) {
    return SizedBox(
      height: 30,
      child: CustomPaint(
        size: const Size(double.infinity, 30),
        painter: _PrecipChartPainter(
          data: minutelyList,
          color: context.accentColor,
        ),
      ),
    );
  }

  /// 四个详情卡片
  Widget _buildDetailCards(
    BuildContext context,
    DailyWeather today,
    SettingsProvider sp,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: _buildInfoCard(
                  context,
                  icon: Icons.water_drop,
                  title: '湿度',
                  value: '${today.humidity}%',
                  subtitle: '露点: ${today.humidity}°',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildInfoCard(
                  context,
                  icon: Icons.wb_sunny_outlined,
                  title: '紫外线指数',
                  value: today.uvIndex,
                  subtitle: _getUvLevel(today.uvIndex),
                  showBar: true,
                  barValue: (double.tryParse(today.uvIndex) ?? 0) / 11,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildInfoCard(
                  context,
                  icon: Icons.visibility,
                  title: '能见度',
                  value: '${today.vis} km',
                  subtitle: _getVisLevel(today.vis),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildInfoCard(
                  context,
                  icon: Icons.speed,
                  title: '气压',
                  value: '${today.pressure} hPa',
                  subtitle: '稳定',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// 信息卡片
  Widget _buildInfoCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String value,
    required String subtitle,
    bool showBar = false,
    double barValue = 0,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: context.cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: context.cardBorderColor, width: 0.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 14, color: context.subtitleColor),
              const SizedBox(width: 6),
              Text(
                title,
                style: TextStyle(fontSize: 12, color: context.subtitleColor),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: context.primaryTextColor,
            ),
          ),
          const SizedBox(height: 4),
          if (showBar)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: barValue.clamp(0.0, 1.0),
                  backgroundColor: context.cardBorderColor,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    context.accentColor,
                  ),
                  minHeight: 4,
                ),
              ),
            ),
          Text(
            subtitle,
            style: TextStyle(fontSize: 11, color: context.subtitleColor),
          ),
        ],
      ),
    );
  }

  /// 3日天气预报
  Widget _buildForecastSection(
    BuildContext context,
    WeatherProvider wp,
    SettingsProvider sp,
  ) {
    final dailyList = wp.weatherData!.daily;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${dailyList.length}日天气预报',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: context.accentColor,
                ),
              ),
              // 日历图标 → 跳转到30天预报页
              IconButton(
                onPressed: () => Navigator.pushNamed(context, '/forecast'),
                icon: Icon(
                  Icons.calendar_month,
                  color: context.primaryTextColor,
                  size: 20,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 150,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: dailyList.length,
              separatorBuilder: (_, __) => const SizedBox(width: 12),
              itemBuilder: (context, index) {
                return _buildForecastCard(context, dailyList[index], sp, index);
              },
            ),
          ),
        ],
      ),
    );
  }

  /// 单个预报卡片
  Widget _buildForecastCard(
    BuildContext context,
    DailyWeather day,
    SettingsProvider sp,
    int index,
  ) {
    String label;
    if (index == 0) {
      label = '今天';
    } else {
      try {
        final dt = DateTime.parse(day.fxDate);
        final weekdays = ['周日', '周一', '周二', '周三', '周四', '周五', '周六'];
        label = weekdays[dt.weekday % 7];
      } catch (_) {
        label = day.fxDate;
      }
    }

    return Container(
      width: 100,
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
      decoration: BoxDecoration(
        color: context.cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: context.cardBorderColor, width: 0.5),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: context.accentColor,
            ),
          ),
          const SizedBox(height: 8),
          Icon(
            WeatherIconHelper.getIconByText(day.textDay),
            size: 28,
            color: context.accentColor,
          ),
          const SizedBox(height: 8),
          Text(
            sp.formatTemp(day.tempMax),
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: context.primaryTextColor,
            ),
          ),
          Text(
            day.textDay,
            style: TextStyle(fontSize: 11, color: context.subtitleColor),
          ),
        ],
      ),
    );
  }

  /// 获取紫外线等级描述
  String _getUvLevel(String uvStr) {
    final uv = int.tryParse(uvStr) ?? 0;
    if (uv <= 2) return '低';
    if (uv <= 5) return '中等';
    if (uv <= 7) return '高';
    if (uv <= 10) return '很高';
    return '极高';
  }

  /// 获取能见度等级描述
  String _getVisLevel(String visStr) {
    final vis = double.tryParse(visStr) ?? 0;
    if (vis >= 10) return '视野清晰';
    if (vis >= 5) return '一般';
    if (vis >= 1) return '较差';
    return '极差';
  }
}

/// 降水量图表 Painter
class _PrecipChartPainter extends CustomPainter {
  final List<dynamic>? data;
  final Color color;

  _PrecipChartPainter({this.data, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color.withValues(alpha: 0.5)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final dashWidth = 6.0;
    final dashSpace = 4.0;
    var startX = 0.0;
    final y = size.height / 2;

    // 绘制虚线
    while (startX < size.width) {
      canvas.drawLine(
        Offset(startX, y),
        Offset((startX + dashWidth).clamp(0, size.width), y),
        paint,
      );
      startX += dashWidth + dashSpace;
    }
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

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
