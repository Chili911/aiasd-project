import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import '../services/api_service.dart';
import '../theme/theme_controller.dart';
import '../widgets/weather_background.dart';
import '../widgets/glass_card.dart';
import 'main_shell.dart';

class VerificationScreen extends StatefulWidget {
  final String email;

  const VerificationScreen({super.key, required this.email});

  @override
  State<VerificationScreen> createState() => _VerificationScreenState();
}

class _VerificationScreenState extends State<VerificationScreen> {
  final codeController = TextEditingController();
  bool loading = false;
  String error = '';

  Future<void> verifyCode() async {
    if (loading) return;

    final code = codeController.text.trim();

    if (!RegExp(r'^\d{4}$').hasMatch(code)) {
      setState(() => error = 'Please enter a valid 4-digit code.');
      return;
    }

    FocusScope.of(context).unfocus();

    setState(() {
      loading = true;
      error = '';
    });

    try {
      await ApiService.login(widget.email, code);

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

  Future<void> resendCode() async {
    if (loading) return;

    setState(() {
      loading = true;
      error = '';
    });

    try {
      await ApiService.sendCode(widget.email);

      if (!mounted) return;

      codeController.clear();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('New verification code sent!'),
        ),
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
    codeController.dispose();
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
                    Align(
                      alignment: Alignment.centerLeft,
                      child: IconButton(
                        onPressed: loading
                            ? null
                            : () => Navigator.pop(context),
                        icon: Icon(
                          Icons.arrow_back_ios_new,
                          color: palette.text,
                        ),
                      ),
                    ),

                    const SizedBox(height: 20),

                    Icon(
                      Icons.cloud_outlined,
                      size: 48,
                      color: palette.accent,
                    ),

                    const SizedBox(height: 10),

                    Text(
                      'Weatherly',
                      style: TextStyle(
                        fontSize: 36,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 2,
                        color: palette.text,
                      ),
                    ),

                    const SizedBox(height: 32),

                    Container(
                      width: 110,
                      height: 110,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: palette.accent.withValues(alpha: 0.15),
                        boxShadow: [
                          BoxShadow(
                            color: palette.accent.withValues(alpha: 0.3),
                            blurRadius: 35,
                            spreadRadius: 5,
                          ),
                        ],
                      ),
                      child: Icon(
                        Icons.mark_email_read_outlined,
                        size: 58,
                        color: palette.accent,
                      ),
                    ),

                    const SizedBox(height: 32),

                    GlassCard(
                      glowing: true,
                      radius: 28,
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            'Check your email',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 27,
                              fontWeight: FontWeight.w600,
                              color: palette.text,
                            ),
                          ),

                          const SizedBox(height: 12),

                          Text(
                            'Enter the 4-digit verification code sent to',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: palette.text.withValues(alpha: 0.7),
                            ),
                          ),

                          const SizedBox(height: 8),

                          Text(
                            widget.email,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: palette.accent,
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          const SizedBox(height: 26),

                          TextField(
                            controller: codeController,
                            enabled: !loading,
                            keyboardType: TextInputType.number,
                            textInputAction: TextInputAction.done,
                            autofillHints: const [
                              AutofillHints.oneTimeCode,
                            ],
                            textAlign: TextAlign.center,
                            maxLength: 4,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                            ],
                            onSubmitted: (_) => verifyCode(),
                            style: TextStyle(
                              color: palette.text,
                              fontSize: 32,
                              letterSpacing: 18,
                              fontWeight: FontWeight.bold,
                            ),
                            decoration: InputDecoration(
                              hintText: '0000',
                              hintStyle: TextStyle(
                                color: palette.text.withValues(alpha: 0.25),
                              ),
                              counterText: '',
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
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: Colors.redAccent,
                              ),
                            ),
                          ],

                          const SizedBox(height: 22),

                          SizedBox(
                            height: 54,
                            child: ElevatedButton(
                              onPressed: loading ? null : verifyCode,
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
                                      'Verify and continue',
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                            ),
                          ),

                          const SizedBox(height: 22),

                          Text(
                            "Didn't receive the code?",
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: palette.text.withValues(alpha: 0.7),
                            ),
                          ),

                          TextButton(
                            onPressed: loading ? null : resendCode,
                            child: Text(
                              'Resend code',
                              style: TextStyle(color: palette.accent),
                            ),
                          ),

                          TextButton(
                            onPressed: loading
                                ? null
                                : () => Navigator.pop(context),
                            child: Text(
                              'Change email address',
                              style: TextStyle(
                                color: palette.text.withValues(alpha: 0.7),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 24),

                    Text(
                      'Your verification code expires after 10 minutes.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 12,
                        color: palette.text.withValues(alpha: 0.5),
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
