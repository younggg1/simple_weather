import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../provider/settings_provider.dart';
import '../service/app_theme.dart';

/// 设置页面
class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final sp = context.watch<SettingsProvider>();

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 顶部导航
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 8, 16, 0),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: Icon(
                        Icons.arrow_back,
                        color: context.primaryTextColor,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '设置',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: context.primaryTextColor,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // ============ 外观设置 ============
              _buildSectionCard(
                context,
                icon: Icons.palette_outlined,
                title: '外观设置',
                children: [
                  _buildSettingRow(
                    context,
                    title: '主题模式',
                    subtitle: '选择应用的外观风格',
                    trailing: _buildToggleButtons(
                      context,
                      options: ['浅色', '深色'],
                      selectedIndex: sp.isDark ? 1 : 0,
                      onSelected: (index) {
                        sp.setThemeMode(
                          index == 0 ? ThemeMode.light : ThemeMode.dark,
                        );
                      },
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              // ============ 偏好设置 ============
              _buildSectionCard(
                context,
                icon: Icons.settings_outlined,
                title: '偏好设置',
                children: [
                  _buildSettingRow(
                    context,
                    title: '温度单位',
                    subtitle: '选择显示温度的单位',
                    trailing: _buildToggleButtons(
                      context,
                      options: ['摄氏度\n(°C)', '华氏度\n(°F)'],
                      selectedIndex: sp.useCelsius ? 0 : 1,
                      onSelected: (index) {
                        sp.setUseCelsius(index == 0);
                      },
                    ),
                  ),
                  Divider(
                    height: 1,
                    indent: 16,
                    endIndent: 16,
                    color: context.cardBorderColor,
                  ),
                  _buildSettingRow(
                    context,
                    title: '风速单位',
                    subtitle: '选择显示风速的单位',
                    trailing: _buildToggleButtons(
                      context,
                      options: ['km/h', 'mph'],
                      selectedIndex: sp.useKmh ? 0 : 1,
                      onSelected: (index) {
                        sp.setUseKmh(index == 0);
                      },
                    ),
                  ),
                ],
              ),

              // 底部 logo
              const SizedBox(height: 60),
              Center(
                child: Column(
                  children: [
                    Icon(
                      Icons.wb_sunny_outlined,
                      size: 36,
                      color: context.accentColor.withValues(alpha: 0.5),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'SIMPLE WEATHER',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 3,
                        color: context.subtitleColor.withValues(alpha: 0.6),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  /// 设置分区卡片
  Widget _buildSectionCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required List<Widget> children,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Container(
        decoration: BoxDecoration(
          color: context.cardColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: context.cardBorderColor, width: 0.5),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 标题
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Row(
                children: [
                  Icon(icon, size: 18, color: context.accentColor),
                  const SizedBox(width: 8),
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: context.primaryTextColor,
                    ),
                  ),
                ],
              ),
            ),
            Divider(height: 1, color: context.cardBorderColor),
            ...children,
          ],
        ),
      ),
    );
  }

  /// 设置行
  Widget _buildSettingRow(
    BuildContext context, {
    required String title,
    required String subtitle,
    required Widget trailing,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                    color: context.primaryTextColor,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: TextStyle(fontSize: 12, color: context.subtitleColor),
                ),
              ],
            ),
          ),
          trailing,
        ],
      ),
    );
  }

  /// 切换开关按钮组
  Widget _buildToggleButtons(
    BuildContext context, {
    required List<String> options,
    required int selectedIndex,
    required ValueChanged<int> onSelected,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: context.surfaceColor,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: List.generate(options.length, (index) {
          final isSelected = index == selectedIndex;
          return GestureDetector(
            onTap: () => onSelected(index),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: isSelected ? context.accentColor : Colors.transparent,
                borderRadius: BorderRadius.circular(24),
              ),
              child: Text(
                options[index],
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                  color: isSelected ? Colors.white : context.subtitleColor,
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}
