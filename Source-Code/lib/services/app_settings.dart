import 'package:material_ui/material_ui.dart';

import 'local_store.dart';

enum AppTextSize { standard, large }

extension AppTextSizeDetails on AppTextSize {
  String get label => this == AppTextSize.large ? 'Large' : 'Standard';
}

class AppSettingsController extends ChangeNotifier {
  static const double largeTextMultiplier = 1.15;

  ThemeMode _themeMode = ThemeMode.system;
  AppTextSize _textSize = AppTextSize.standard;
  bool _confirmLogout = false;
  bool _disposed = false;

  ThemeMode get themeMode => _themeMode;
  AppTextSize get textSize => _textSize;
  bool get confirmLogout => _confirmLogout;
  double get textScaleMultiplier =>
      _textSize == AppTextSize.large ? largeTextMultiplier : 1.0;

  Future<void> load() async {
    var themeName = 'system';
    var textSizeName = 'standard';
    var confirmLogout = false;
    try {
      themeName = await LocalStore.getThemeModeName();
      textSizeName = await LocalStore.getTextSizeName();
      confirmLogout = await LocalStore.getConfirmLogout();
    } catch (_) {
      themeName = 'system';
      textSizeName = 'standard';
      confirmLogout = false;
    }

    _themeMode = ThemeMode.values.firstWhere(
      (mode) => mode.name == themeName,
      orElse: () => ThemeMode.system,
    );
    _textSize = AppTextSize.values.firstWhere(
      (size) => size.name == textSizeName,
      orElse: () => AppTextSize.standard,
    );
    _confirmLogout = confirmLogout;
    _notify();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    if (_themeMode == mode) {
      return;
    }
    _themeMode = mode;
    _notify();
    try {
      await LocalStore.saveThemeModeName(mode.name);
    } catch (_) {}
  }

  Future<void> setTextSize(AppTextSize size) async {
    if (_textSize == size) {
      return;
    }
    _textSize = size;
    _notify();
    try {
      await LocalStore.saveTextSizeName(size.name);
    } catch (_) {}
  }

  Future<void> setConfirmLogout(bool value) async {
    if (_confirmLogout == value) {
      return;
    }
    _confirmLogout = value;
    _notify();
    try {
      await LocalStore.saveConfirmLogout(value);
    } catch (_) {}
  }

  void _notify() {
    if (!_disposed) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}

class AppSettingsScope extends InheritedNotifier<AppSettingsController> {
  const AppSettingsScope({
    super.key,
    required AppSettingsController controller,
    required super.child,
  }) : super(notifier: controller);

  static AppSettingsController of(BuildContext context) {
    final scope = context
        .dependOnInheritedWidgetOfExactType<AppSettingsScope>();
    assert(
      scope != null,
      'AppSettingsScope was not found above the current context.',
    );
    return scope!.notifier!;
  }
}
