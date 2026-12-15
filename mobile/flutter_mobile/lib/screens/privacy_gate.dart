import 'package:url_launcher/url_launcher.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'login_screen.dart';

class PrivacyGate extends StatefulWidget {
  const PrivacyGate({super.key});

  @override
  State<PrivacyGate> createState() => _PrivacyGateState();
}

class _PrivacyGateState extends State<PrivacyGate> {
  static const consentKey = 'privacy_consent_2026_12_15';

  bool loading = true;
  bool accepted = false;

  @override
  void initState() {
    super.initState();
    loadConsent();
  }

  Future<void> loadConsent() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;

    setState(() {
      accepted = prefs.getBool(consentKey) ?? false;
      loading = false;
    });
  }

  Future<void> acceptPrivacy() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = await prefs.setBool(consentKey, true);

    if (!mounted) return;

    if (saved) {
      setState(() => accepted = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (accepted) return const LoginScreen();

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(28),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                children: [
                  const Icon(Icons.shield_outlined, size: 64),
                  const SizedBox(height: 20),
                  const Text(
                    'Your privacy matters',
                    style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Weatherly uses your email for verification '
                    'and your selected location for weather forecasts. '
                    'Avatar and wardrobe preferences are stored locally.\n\n'
                    'AI processing requires separate consent. '
                    'Please read our privacy policy before continuing.',
                  ),
                  const SizedBox(height: 16),
                  TextButton(
                    onPressed: () => showPrivacyPolicy(context),
                    child: const Text('Read Privacy Policy'),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: acceptPrivacy,
                      child: const Text('Agree and continue'),
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'You can decline and close the app. '
                            'No login request has been sent.',
                          ),
                        ),
                      );
                    },
                    child: const Text('Decline'),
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

Future<void> showPrivacyPolicy(BuildContext context) async {
  await showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Weatherly Privacy Policy'),
      content: const SingleChildScrollView(child: Text(privacyPolicyText)),
      actions: [
        TextButton(
          onPressed: () async {
            try {
              final opened = await launchUrl(
                Uri.parse('https://weatherly-v11.onrender.com/privacy'),
                mode: LaunchMode.externalApplication,
              );
              if (!opened) throw Exception('Unable to open link');
            } catch (_) {
              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Unable to open the online privacy policy.'),
                ),
              );
            }
          },
          child: const Text('View online'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Close'),
        ),
      ],
    ),
  );
}

const String privacyPolicyText = r'''
# Weatherly Privacy Policy

Last updated: December 15, 2026

## Developer and Contact

Weatherly is developed by Khadija Sabir as a university
software development project.

Privacy and support contact: kha4ijsabir@gmail.com

## Information We Process

Weatherly processes your email address for password-free
authentication using a four-digit verification code.

Your selected city, country and coordinates are used to
retrieve weather forecasts and provide outfit recommendations.

Your avatar, saved outfits, selected location and appearance
preferences are stored locally on your device.

## Third-Party Services

Weatherly uses the following services:

- Render: backend hosting.
- EmailJS: delivery of email verification codes.
- Open-Meteo: weather forecasts and location searches.
- WeatherAPI: backup weather forecasts.
- Cloudflare: weather request proxy.
- Groq: AI response generation and content safety checks.
- Upstash Redis: weather caching, usage limits and chatbot reports.

These services process information necessary to provide
their respective functions.

## Artificial Intelligence

Before using the chatbot, users are asked to consent to
the transmission of their messages and selected city and
country to Groq.

Weatherly checks chatbot inputs and generated responses
for inappropriate content.

AI-generated responses are identified within the application.
AI responses may be inaccurate and should not replace
professional advice or official weather warnings.

Users should not enter passwords, financial information
or sensitive personal information into the chatbot.

## Content Reporting

Users can report chatbot responses for safety review.

Reports contain the reported response, reporting reason,
timestamp and a hashed account identifier.

Reports are retained for up to 30 days.

## Demo Access

Demo access creates a temporary account identifier without
requiring an email address or verification code.

Demo authentication sessions expire after one hour.
Hashed IP addresses are used for temporary abuse-prevention
rate limits. Demo users share a daily AI usage allowance.

## Data Retention

Authentication information is held in server memory.
Verification codes expire after 10 minutes.

Chatbot usage counters expire around midnight UTC.
Weather cache entries expire within 24 hours.

Local preferences remain on the device until removed.

Third-party providers may retain information according
to their own privacy policies and applicable obligations.

## User Rights and Data Deletion

Users may contact kha4ijsabir@gmail.com to request access,
correction or deletion of their personal information,
or to raise privacy concerns.

Users can initiate account deletion through Settings >
Delete account within Weatherly.

Deletion removes server-side authentication sessions,
stored chatbot reports and account-specific avatar and
wardrobe data on the current device.

Temporary hashed abuse-prevention counters remain until
their scheduled expiry to prevent misuse.

Data stored on other devices or retained independently
by third-party providers is not automatically deleted.

## Policy Updates

This policy may be updated when Weatherly's features or
data processing practices change.

''';
