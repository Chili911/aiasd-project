import 'package:material_ui/material_ui.dart';
import '../theme/theme_controller.dart';
import 'home_screen.dart';
import 'outfits_screen.dart';
import 'avatar_screen.dart';
import 'chat_screen.dart';
import 'settings_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int selectedIndex = 0;

  final screens = const [
    HomeScreen(),
    OutfitsScreen(),
    AvatarScreen(),
    ChatScreen(),
    SettingsScreen(),
  ];

  final labels = const [
    'Home',
    'Outfits',
    'Avatar',
    'AI Chat',
    'Settings',
  ];

  final icons = const [
    Icons.home_outlined,
    Icons.checkroom_outlined,
    Icons.person_outline,
    Icons.chat_bubble_outline,
    Icons.settings_outlined,
  ];

  final selectedIcons = const [
    Icons.home_rounded,
    Icons.checkroom,
    Icons.person,
    Icons.chat_bubble,
    Icons.settings,
  ];

  @override
  Widget build(BuildContext context) {
    final palette = ThemeController.of(context);

    return Scaffold(
      body: IndexedStack(
        index: selectedIndex,
        children: screens,
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          gradient: palette.gradient,
        ),
        child: SafeArea(
          top: false,
          child: Center(
            heightFactor: 1,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Container(
                margin: const EdgeInsets.fromLTRB(12, 6, 12, 12),
                padding: const EdgeInsets.symmetric(
                  horizontal: 4,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: palette.glassColor,
                  borderRadius: BorderRadius.circular(30),
                  border: Border.all(
                    color: palette.accent.withValues(alpha: 0.3),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: palette.accent.withValues(alpha: 0.12),
                      blurRadius: 20,
                    ),
                  ],
                ),
                child: Row(
                  children: List.generate(screens.length, (index) {
                    final selected = selectedIndex == index;

                    return Expanded(
                      child: InkWell(
                        borderRadius: BorderRadius.circular(20),
                        onTap: () {
                          setState(() => selectedIndex = index);
                        },
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            vertical: 4,
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              AnimatedContainer(
                                duration: const Duration(
                                  milliseconds: 200,
                                ),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  color: selected
                                      ? palette.accent.withValues(
                                          alpha: 0.25,
                                        )
                                      : Colors.transparent,
                                  borderRadius:
                                      BorderRadius.circular(18),
                                ),
                                child: Icon(
                                  selected
                                      ? selectedIcons[index]
                                      : icons[index],
                                  color: selected
                                      ? palette.accent
                                      : palette.text.withValues(
                                          alpha: 0.65,
                                        ),
                                  size: 24,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                labels[index],
                                style: TextStyle(
                                  fontSize: 10,
                                  color: selected
                                      ? palette.accent
                                      : palette.text.withValues(
                                          alpha: 0.65,
                                        ),
                                  fontWeight: selected
                                      ? FontWeight.bold
                                      : FontWeight.normal,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
