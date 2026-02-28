import 'package:flutter/material.dart';
import '../pages/home_page.dart';
import '../pages/city_manage_page.dart';
import '../pages/settings_page.dart';
import '../pages/forecast_page.dart';

/// 路由配置
class AppRouter {
  static const String home = '/';
  static const String cities = '/cities';
  static const String settings = '/settings';
  static const String forecast = '/forecast';

  static Route<dynamic> generateRoute(RouteSettings routeSettings) {
    switch (routeSettings.name) {
      case home:
        return MaterialPageRoute(builder: (_) => const HomePage());
      case cities:
        return MaterialPageRoute(builder: (_) => const CityManagePage());
      case settings:
        return _buildSlideRoute(const SettingsPage());
      case forecast:
        return _buildSlideRoute(const ForecastPage());
      default:
        return MaterialPageRoute(
          builder: (_) => Scaffold(
            body: Center(child: Text('页面未找到: ${routeSettings.name}')),
          ),
        );
    }
  }

  /// 滑入动画路由
  static PageRouteBuilder _buildSlideRoute(Widget page) {
    return PageRouteBuilder(
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        const begin = Offset(1.0, 0.0);
        const end = Offset.zero;
        const curve = Curves.easeInOutCubic;
        final tween = Tween(
          begin: begin,
          end: end,
        ).chain(CurveTween(curve: curve));
        return SlideTransition(position: animation.drive(tween), child: child);
      },
      transitionDuration: const Duration(milliseconds: 300),
    );
  }
}
