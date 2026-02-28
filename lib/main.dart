import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'provider/weather_provider.dart';
import 'provider/settings_provider.dart';
import 'router/app_router.dart';
import 'service/app_theme.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => SettingsProvider()..init()),
        ChangeNotifierProvider(create: (_) => WeatherProvider()..init()),
      ],
      child: const WeatherPulseApp(),
    ),
  );
}

/// Weather Pulse 主应用
class WeatherPulseApp extends StatelessWidget {
  const WeatherPulseApp({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();

    return MaterialApp(
      title: 'Weather Pulse',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: settings.themeMode,
      initialRoute: AppRouter.home,
      onGenerateRoute: AppRouter.generateRoute,
    );
  }
}
