import 'package:material_ui/material_ui.dart';

import '../models/app_user.dart';
import '../routes/app_routes.dart';
import '../services/app_settings.dart';
import '../services/local_store.dart';
import 'dashboard_tab.dart';
import 'learn_tab.dart';
import 'profile_tab.dart';
import 'quiz_tab.dart';
import 'saved_tab.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;
  AppUser? _user;
  String? _sessionEmail;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    final email = await LocalStore.getSessionEmail();
    final user = email == null ? null : await LocalStore.findUserByEmail(email);
    if (!mounted) {
      return;
    }
    setState(() {
      _sessionEmail = email;
      _user = user;
    });
  }

  Future<void> _logout() async {
    final settings = AppSettingsScope.of(context);
    if (settings.confirmLogout) {
      final shouldLogout = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Log out?'),
          content: const Text('Your saved progress stays on this device.'),
          actions: [
            TextButton(
              key: const ValueKey('cancel-logout-button'),
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              key: const ValueKey('confirm-logout-button'),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Log out'),
            ),
          ],
        ),
      );
      if (shouldLogout != true || !mounted) {
        return;
      }
    }
    await LocalStore.clearSession();
    if (!mounted) {
      return;
    }
    Navigator.of(context).pushNamedAndRemoveUntil(
      AppRoutes.login,
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Refundia'),
        actions: [
          IconButton(
            tooltip: 'Logout',
            onPressed: _logout,
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: SafeArea(
        child: switch (_selectedIndex) {
          0 => DashboardTab(
              user: _user,
              sessionEmail: _sessionEmail,
              onOpenLearn: () => setState(() => _selectedIndex = 1),
            ),
          1 => const LearnTab(),
          2 => QuizTab(
              onBackToDashboard: () => setState(() => _selectedIndex = 0),
            ),
          3 => SavedTab(
              onOpenLearn: () => setState(() => _selectedIndex = 1),
            ),
          _ => ProfileTab(
              user: _user,
              sessionEmail: _sessionEmail,
              onLogout: _logout,
              onProfileUpdated: _loadProfile,
            ),
        },
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) {
          setState(() => _selectedIndex = index);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.menu_book_outlined),
            selectedIcon: Icon(Icons.menu_book_rounded),
            label: 'Learn',
          ),
          NavigationDestination(
            icon: Icon(Icons.quiz_outlined),
            selectedIcon: Icon(Icons.quiz_rounded),
            label: 'Quiz',
          ),
          NavigationDestination(
            icon: Icon(Icons.bookmark_outline_rounded),
            selectedIcon: Icon(Icons.bookmark_rounded),
            label: 'Saved',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon: Icon(Icons.person_rounded),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
