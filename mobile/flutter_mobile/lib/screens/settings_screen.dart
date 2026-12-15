import 'package:shared_preferences/shared_preferences.dart';

import '../services/location_service.dart';
import '../services/wardrobe_service.dart';

import 'package:material_ui/material_ui.dart';

import '../services/api_service.dart';
import '../theme/app_theme.dart';
import '../theme/theme_controller.dart';
import '../widgets/weather_background.dart';
import '../widgets/glass_card.dart';
import 'login_screen.dart';
import 'privacy_gate.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  String email = '';
  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadProfile();
  }

  Future<void> loadProfile() async {
    try {
      final profile = await ApiService.getProfile();

      if (!mounted) return;

      setState(() {
        email = profile['email']?.toString() ?? 'Weatherly user';
        loading = false;
      });
    } catch (_) {
      if (!mounted) return;

      setState(() {
        email = 'Profile unavailable';
        loading = false;
      });
    }
  }

  Future<void> logout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Log out?'),
        content: const Text('Are you sure you want to log out of Weatherly?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Log out'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    ApiService.logout();

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  bool deletingAccount = false;

  Future<void> deleteAccount() async {
    if (deletingAccount) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete account?'),
        content: const Text(
          'This will delete your Weatherly account data, '
          'saved outfits, avatar and stored chatbot reports. '
          'You will be signed out. This cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(
              'Delete account',
              style: TextStyle(color: Colors.redAccent),
            ),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    setState(() => deletingAccount = true);

    try {
      final key = await WardrobeService.accountKey();
      final prefs = await SharedPreferences.getInstance();

      final result = await ApiService.post('/account/delete', {});

      if (result['deleted'] != true) {
        throw Exception('Account deletion failed.');
      }

      await prefs.remove('${key}_avatar');
      await prefs.remove('${key}_outfits');
      await LocationService.clearLocation();

      WardrobeService.revision.value++;
      ApiService.logout();

      if (!mounted) return;

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const LoginScreen()),
        (route) => false,
      );
    } catch (_) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Could not complete account deletion. '
            'Please contact Weatherly support if needed.',
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => deletingAccount = false);
      }
    }
  }

  void showPrivacy() {
    showPrivacyPolicy(context);
  }

  Widget sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(top: 24, bottom: 12),
      child: Text(
        title,
        style: TextStyle(
          color: ThemeController.of(context).text,
          fontSize: 18,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget themeOption(WeatherlyTheme theme) {
    final palette = AppTheme.palettes[theme]!;
    final current = ThemeController.of(context);
    final selected = ThemeController.selectedTheme.value == theme;

    return GestureDetector(
      onTap: () async {
        await ThemeController.changeTheme(theme);
        if (mounted) setState(() {});
      },
      child: Column(
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            height: 72,
            decoration: BoxDecoration(
              gradient: palette.gradient,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: selected
                    ? current.accent
                    : current.text.withValues(alpha: 0.15),
                width: selected ? 3 : 1,
              ),
            ),
            child: Stack(
              children: [
                Positioned(
                  left: 12,
                  top: 12,
                  child: Container(
                    width: 28,
                    height: 6,
                    decoration: BoxDecoration(
                      color: palette.text,
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
                Positioned(
                  left: 12,
                  bottom: 12,
                  child: Container(
                    width: 42,
                    height: 22,
                    decoration: BoxDecoration(
                      color: palette.glassColor,
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
                Positioned(
                  right: 10,
                  top: 10,
                  child: Icon(
                    selected ? Icons.check_circle : Icons.circle,
                    color: palette.accent,
                    size: 22,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 7),
          Text(
            palette.name,
            style: TextStyle(
              color: current.text,
              fontSize: 12,
              fontWeight: selected ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }

  Widget settingRow({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    bool danger = false,
  }) {
    final palette = ThemeController.of(context);
    final color = danger ? Colors.redAccent : palette.accent;

    return ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
      leading: Icon(icon, color: color),
      title: Text(
        title,
        style: TextStyle(
          color: danger ? color : palette.text,
          fontWeight: FontWeight.w500,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: TextStyle(
          color: palette.text.withValues(alpha: 0.6),
          fontSize: 12,
        ),
      ),
      trailing: Icon(Icons.chevron_right, color: color),
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = ThemeController.of(context);

    return Scaffold(
      body: WeatherBackground(
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  Text(
                    'Settings',
                    style: TextStyle(
                      color: palette.text,
                      fontSize: 32,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Make Weatherly yours',
                    style: TextStyle(
                      color: palette.text.withValues(alpha: 0.65),
                    ),
                  ),
                  const SizedBox(height: 24),

                  GlassCard(
                    glowing: true,
                    child: Column(
                      children: [
                        CircleAvatar(
                          radius: 43,
                          backgroundColor: palette.accent.withValues(
                            alpha: 0.2,
                          ),
                          child: Icon(
                            Icons.person,
                            size: 48,
                            color: palette.accent,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'My Profile',
                          style: TextStyle(
                            color: palette.text,
                            fontSize: 22,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 6),
                        if (loading)
                          const CircularProgressIndicator()
                        else
                          Text(
                            email,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: palette.text.withValues(alpha: 0.7),
                            ),
                          ),
                        if (!loading && email == 'Profile unavailable')
                          TextButton(
                            onPressed: loadProfile,
                            child: const Text('Retry'),
                          ),
                      ],
                    ),
                  ),

                  sectionTitle('Appearance'),

                  GlassCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Choose your theme',
                          style: TextStyle(color: palette.text, fontSize: 16),
                        ),
                        const SizedBox(height: 16),
                        GridView.count(
                          crossAxisCount: 3,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                          childAspectRatio: 1.05,
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          children: WeatherlyTheme.values
                              .map(themeOption)
                              .toList(),
                        ),
                      ],
                    ),
                  ),

                  sectionTitle('Account'),

                  GlassCard(
                    child: Column(
                      children: [
                        settingRow(
                          icon: Icons.shield_outlined,
                          title: 'Privacy',
                          subtitle: 'How Weatherly uses your data',
                          onTap: showPrivacy,
                        ),
                        const Divider(),
                        settingRow(
                          icon: Icons.delete_forever_outlined,
                          title: 'Delete account',
                          subtitle: 'Permanently remove account data',
                          onTap: deleteAccount,
                          danger: true,
                        ),
                        const Divider(),
                        settingRow(
                          icon: Icons.logout,
                          title: 'Log out',
                          subtitle: 'Sign out of your account',
                          onTap: logout,
                          danger: true,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),
                  Text(
                    'Weatherly V1.1',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: palette.text.withValues(alpha: 0.5),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
