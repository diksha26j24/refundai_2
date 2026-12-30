import 'package:material_ui/material_ui.dart';

import 'routes/app_routes.dart';
import 'theme/app_theme.dart';

class RefundiaApp extends StatelessWidget {
  const RefundiaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Refundia',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      initialRoute: AppRoutes.splash,
      routes: AppRoutes.routes,
    );
  }
}
