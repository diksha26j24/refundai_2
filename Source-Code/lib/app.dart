import 'package:material_ui/material_ui.dart';

import 'routes/app_routes.dart';
import 'services/app_settings.dart';
import 'theme/app_theme.dart';

class RefundiaApp extends StatefulWidget {
  const RefundiaApp({super.key});

  @override
  State<RefundiaApp> createState() => _RefundiaAppState();
}

class _RefundiaAppState extends State<RefundiaApp> {
  late final AppSettingsController _settings;

  @override
  void initState() {
    super.initState();
    _settings = AppSettingsController();
    _settings.load();
  }

  @override
  void dispose() {
    _settings.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _settings,
      builder: (context, _) {
        return AppSettingsScope(
          controller: _settings,
          child: MaterialApp(
            title: 'Refundia',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            themeMode: _settings.themeMode,
            initialRoute: AppRoutes.splash,
            routes: AppRoutes.routes,
            builder: (context, child) {
              final media = MediaQuery.of(context);
              final textScaler = _settings.textSize == AppTextSize.large
                  ? TextScaler.linear(
                      media.textScaler.scale(1) *
                          AppSettingsController.largeTextMultiplier,
                    )
                  : media.textScaler;
              return MediaQuery(
                data: media.copyWith(textScaler: textScaler),
                child: child ?? const SizedBox.shrink(),
              );
            },
          ),
        );
      },
    );
  }
}
