import 'main_shell.dart';

import 'package:material_ui/material_ui.dart';

import '../services/api_service.dart';
import '../theme/theme_controller.dart';
import '../widgets/weather_background.dart';
import '../widgets/glass_card.dart';
import '../widgets/weather_artwork.dart';
import 'verification_screen.dart';
import 'privacy_gate.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final emailController = TextEditingController();
  bool loading = false;
  String error = '';

  Future<void> sendCode() async {
    if (loading) return;

    final email = emailController.text.trim();

    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
      setState(() => error = 'Please enter a valid email address.');
      return;
    }

    FocusScope.of(context).unfocus();

    setState(() {
      loading = true;
      error = '';
    });

    try {
      await ApiService.sendCode(email);

      if (!mounted) return;

      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => VerificationScreen(email: email)),
      );
    } catch (e) {
      if (mounted) {
        setState(() {
          error = e.toString().replaceFirst('Exception: ', '');
        });
      }
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  Future<void> demoLogin() async {
    if (loading) return;

    setState(() {
      loading = true;
      error = '';
    });

    try {
      await ApiService.demoLogin();

      if (!mounted) return;

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const MainShell()),
        (route) => false,
      );
    } catch (e) {
      if (mounted) {
        setState(() {
          error = e.toString().replaceFirst('Exception: ', '');
        });
      }
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  void dispose() {
    emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = ThemeController.of(context);

    return Scaffold(
      body: WeatherBackground(
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 390),
                child: Column(
                  children: [
                    Icon(Icons.cloud_outlined, size: 58, color: palette.accent),
                    const SizedBox(height: 8),

                    Text(
                      'Weatherly',
                      style: TextStyle(
                        fontSize: 42,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 2,
                        color: palette.text,
                      ),
                    ),

                    const SizedBox(height: 8),

                    Text(
                      'Your weather. Your style.',
                      style: TextStyle(
                        fontSize: 16,
                        color: palette.text.withValues(alpha: 0.7),
                      ),
                    ),

                    WeatherArtwork(
                      condition: 'Clear',
                      isDay: !palette.isDark,
                      height: 210,
                    ),

                    GlassCard(
                      glowing: true,
                      radius: 28,
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            'Welcome to Weatherly',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w600,
                              color: palette.text,
                            ),
                          ),

                          const SizedBox(height: 10),

                          Text(
                            'Discover your weather and find your perfect outfit.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: palette.text.withValues(alpha: 0.7),
                            ),
                          ),

                          const SizedBox(height: 24),

                          TextField(
                            controller: emailController,
                            enabled: !loading,
                            keyboardType: TextInputType.emailAddress,
                            textInputAction: TextInputAction.done,
                            autofillHints: const [AutofillHints.email],
                            onSubmitted: (_) => sendCode(),
                            style: TextStyle(color: palette.text),
                            decoration: InputDecoration(
                              hintText: 'Enter your email',
                              hintStyle: TextStyle(
                                color: palette.text.withValues(alpha: 0.5),
                              ),
                              prefixIcon: Icon(
                                Icons.email_outlined,
                                color: palette.accent,
                              ),
                              filled: true,
                              fillColor: palette.glassColor,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(18),
                              ),
                            ),
                          ),

                          if (error.isNotEmpty) ...[
                            const SizedBox(height: 12),
                            Text(
                              error,
                              style: const TextStyle(
                                color: Colors.redAccent,
                                fontSize: 13,
                              ),
                            ),
                          ],

                          const SizedBox(height: 12),
                          const Text(
                            'Please read our Privacy Policy before signing in or creating an account.',
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 12),
                          ),
                          TextButton(
                            onPressed: () => showPrivacyPolicy(context),
                            child: const Text('Read Privacy Policy'),
                          ),
                          const SizedBox(height: 20),

                          SizedBox(
                            height: 54,
                            child: ElevatedButton(
                              onPressed: loading ? null : sendCode,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: palette.accent,
                                foregroundColor: palette.isDark
                                    ? Colors.black87
                                    : Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(18),
                                ),
                              ),
                              child: loading
                                  ? const SizedBox(
                                      width: 24,
                                      height: 24,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : const Text(
                                      'Send verification code',
                                      style: TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 16),
                    OutlinedButton.icon(
                      onPressed: loading ? null : demoLogin,
                      icon: const Icon(Icons.play_circle_outline),
                      label: const Text('Demo'),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Explore Weatherly without email verification. '
                      'Demo sessions are temporary.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 12),
                    ),

                    const SizedBox(height: 24),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.lock_outline,
                          size: 15,
                          color: palette.accent,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Secure password-free login',
                          style: TextStyle(
                            fontSize: 12,
                            color: palette.text.withValues(alpha: 0.6),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 16),

                    Text(
                      'Weatherly V1.1',
                      style: TextStyle(
                        fontSize: 11,
                        color: palette.text.withValues(alpha: 0.4),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
