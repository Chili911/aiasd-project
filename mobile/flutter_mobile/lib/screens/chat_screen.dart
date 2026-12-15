import 'package:material_ui/material_ui.dart';

import '../services/api_service.dart';
import '../services/location_service.dart';
import '../theme/theme_controller.dart';
import '../widgets/weather_background.dart';
import '../widgets/glass_card.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController controller = TextEditingController();
  final ScrollController scrollController = ScrollController();

  bool loading = false;
  bool aiConsent = false;
  bool consentPending = false;

  Future<bool> requestAiConsent() async {
    if (aiConsent) return true;

    final accepted = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('AI privacy consent'),
        content: const Text(
          'Weatherly sends your chat message and selected city '
          'and country to Groq for AI generation and safety checks. '
          'Please do not enter passwords, financial information '
          'or sensitive personal details. AI answers may be inaccurate. '
          'Do you agree to this processing?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Decline'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Agree'),
          ),
        ],
      ),
    );

    aiConsent = accepted == true;
    return aiConsent;
  }

  Future<void> reportAnswer(Map<String, String> message) async {
    if (message['reported'] == 'true' || message['reporting'] == 'true') return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Report AI response?'),
        content: const Text(
          'This response and your account identifier will be '
          'submitted to Weatherly for safety review.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Report'),
          ),
        ],
      ),
    );

    if (confirmed != true ||
        !mounted ||
        message['reported'] == 'true' ||
        message['reporting'] == 'true') {
      return;
    }

    setState(() => message['reporting'] = 'true');

    try {
      final result = await ApiService.post('/chat/report', {
        'answer': message['text'] ?? '',
        'reason': 'User reported inappropriate AI content',
      });

      if (result['reported'] != true) {
        throw Exception('Report was not accepted.');
      }

      if (!mounted) return;
      setState(() => message['reported'] = 'true');

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Report submitted. Thank you.')),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Report failed. Please try again.')),
      );
    } finally {
      if (mounted) {
        setState(() => message.remove('reporting'));
      }
    }
  }

  final List<Map<String, String>> messages = [
    {
      'role': 'assistant',
      'text': 'Hi! I am your Weatherly AI assistant. Ask me about weather, clothing or what to wear today!',
    },
  ];

  final suggestions = [
    'What should I wear today?',
    'What should I wear in rainy weather?',
    'How should I dress for cold weather?',
    'What should I pack for a winter trip?',
  ];

  void scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !scrollController.hasClients) return;

      scrollController.animateTo(
        scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    });
  }

  Future<void> sendMessage([String? suggestion]) async {
    final message = (suggestion ?? controller.text).trim();

    if (message.isEmpty || loading || consentPending) return;

    if (message.length > 1500) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please shorten your message.')),
      );
      return;
    }

    consentPending = true;
    bool accepted;
    try {
      accepted = await requestAiConsent();
    } finally {
      consentPending = false;
    }

    if (!accepted || !mounted || loading) return;

    setState(() {
      messages.add({'role': 'user', 'text': message});
      loading = true;
    });

    controller.clear();
    scrollToBottom();

    try {
      final city = LocationService.city;
      final country = LocationService.country;

      final response = await ApiService.post('/chat', {
        'message': message,
        'city': city,
        'country': country,
      });

      final answer = response['answer']?.toString().trim() ?? '';

      if (answer.isEmpty) {
        throw Exception('The assistant returned an empty response.');
      }

      if (!mounted) return;

      setState(() {
        messages.add({
          'role': 'assistant',
          'text': answer,
          'generated': 'true',
          'blocked': response['blocked'] == true ? 'true' : 'false',
        });
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        messages.add({
          'role': 'error',
          'text': error.toString().replaceFirst('Exception: ', ''),
        });
      });
    } finally {
      if (mounted) {
        setState(() => loading = false);
        scrollToBottom();
      }
    }
  }

  Widget messageBubble(Map<String, String> message) {
    final palette = ThemeController.of(context);
    final isUser = message['role'] == 'user';
    final isError = message['role'] == 'error';

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        mainAxisAlignment: isUser
            ? MainAxisAlignment.end
            : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!isUser) ...[
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: palette.accent.withValues(alpha: 0.18),
                boxShadow: [
                  BoxShadow(
                    color: palette.accent.withValues(alpha: 0.25),
                    blurRadius: 12,
                  ),
                ],
              ),
              child: Icon(
                isError ? Icons.error_outline : Icons.auto_awesome,
                color: isError ? Colors.redAccent : palette.accent,
                size: 20,
              ),
            ),
            const SizedBox(width: 10),
          ],
          Flexible(
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isUser
                    ? palette.accent
                    : isError
                    ? Colors.redAccent.withValues(alpha: 0.12)
                    : palette.glassColor,
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(22),
                  topRight: const Radius.circular(22),
                  bottomLeft: Radius.circular(isUser ? 22 : 5),
                  bottomRight: Radius.circular(isUser ? 5 : 22),
                ),
                border: Border.all(
                  color: palette.accent.withValues(alpha: 0.2),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (message['generated'] == 'true')
                    Text(
                      message['blocked'] == 'true'
                          ? 'Safety notice'
                          : 'AI-generated content',
                      style: TextStyle(
                        fontSize: 11,
                        color: palette.accent,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  Text(
                    message['text'] ?? '',
                    style: TextStyle(
                      fontSize: 15,
                      height: 1.5,
                      color: isUser
                          ? (palette.isDark ? Colors.black87 : Colors.white)
                          : palette.text,
                    ),
                  ),
                  if (message['generated'] == 'true')
                    TextButton.icon(
                      onPressed:
                          message['reported'] == 'true' ||
                              message['reporting'] == 'true'
                          ? null
                          : () => reportAnswer(message),
                      icon: const Icon(Icons.flag_outlined, size: 16),
                      label: Text(
                        message['reported'] == 'true'
                            ? 'Reported'
                            : message['reporting'] == 'true'
                            ? 'Reporting...'
                            : 'Report response',
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    controller.dispose();
    scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = ThemeController.of(context);

    return Scaffold(
      body: WeatherBackground(
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 600),
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 12, 12, 8),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Weatherly AI',
                            style: TextStyle(
                              color: palette.text,
                              fontSize: 26,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        IconButton(
                          tooltip: 'Clear conversation',
                          onPressed: loading
                              ? null
                              : () {
                                  setState(() {
                                    messages.clear();
                                    messages.add({
                                      'role': 'assistant',
                                      'text': 'Hi! How can I help you today?',
                                    });
                                  });
                                },
                          icon: Icon(
                            Icons.delete_outline,
                            color: palette.accent,
                          ),
                        ),
                      ],
                    ),
                  ),

                  Expanded(
                    child: ListView(
                      controller: scrollController,
                      padding: const EdgeInsets.all(16),
                      children: [
                        GlassCard(
                          glowing: true,
                          child: Column(
                            children: [
                              Container(
                                width: 82,
                                height: 82,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  gradient: RadialGradient(
                                    colors: [
                                      palette.accent.withValues(alpha: 0.65),
                                      palette.accent.withValues(alpha: 0.12),
                                    ],
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: palette.accent.withValues(
                                        alpha: 0.35,
                                      ),
                                      blurRadius: 30,
                                      spreadRadius: 3,
                                    ),
                                  ],
                                ),
                                child: Icon(
                                  Icons.auto_awesome,
                                  color: palette.text,
                                  size: 38,
                                ),
                              ),

                              const SizedBox(height: 12),

                              Text(
                                'Your personal AI assistant',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: palette.text,
                                  fontSize: 18,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),

                              const SizedBox(height: 6),

                              Text(
                                'Weather, outfits and weather-related styling advice',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: palette.text.withValues(alpha: 0.65),
                                  fontSize: 12,
                                ),
                              ),

                              const SizedBox(height: 12),

                              ValueListenableBuilder<Map<String, dynamic>?>(
                                valueListenable:
                                    LocationService.selectedLocation,
                                builder: (context, location, child) {
                                  return Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        Icons.location_on_outlined,
                                        color: palette.accent,
                                        size: 16,
                                      ),
                                      const SizedBox(width: 5),
                                      Flexible(
                                        child: Text(
                                          location == null
                                              ? 'No location selected'
                                              : '${location['city']}, ${location['country']}',
                                          style: TextStyle(
                                            color: palette.accent,
                                            fontSize: 12,
                                          ),
                                        ),
                                      ),
                                    ],
                                  );
                                },
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 24),

                        ...messages.map(messageBubble),

                        if (messages.length == 1) ...[
                          Text(
                            'Try asking me',
                            style: TextStyle(
                              color: palette.text.withValues(alpha: 0.65),
                              fontSize: 13,
                            ),
                          ),

                          const SizedBox(height: 10),

                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: suggestions.map((question) {
                              return ActionChip(
                                backgroundColor: palette.glassColor,
                                side: BorderSide(
                                  color: palette.accent.withValues(alpha: 0.3),
                                ),
                                avatar: Icon(
                                  Icons.auto_awesome,
                                  color: palette.accent,
                                  size: 15,
                                ),
                                label: Text(
                                  question,
                                  style: TextStyle(
                                    color: palette.text,
                                    fontSize: 12,
                                  ),
                                ),
                                onPressed: loading
                                    ? null
                                    : () => sendMessage(question),
                              );
                            }).toList(),
                          ),
                        ],

                        if (loading)
                          Padding(
                            padding: const EdgeInsets.all(12),
                            child: Row(
                              children: [
                                SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: palette.accent,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Flexible(
                                  child: Text(
                                    'Weatherly is thinking...',
                                    style: TextStyle(color: palette.text),
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),

                  Text(
                    '20 messages per day',
                    style: TextStyle(
                      fontSize: 11,
                      color: palette.text.withValues(alpha: 0.5),
                    ),
                  ),

                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
                    child: GlassCard(
                      radius: 26,
                      padding: const EdgeInsets.all(8),
                      child: Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: controller,
                              maxLength: 1500,
                              textInputAction: TextInputAction.send,
                              onSubmitted: (_) => sendMessage(),
                              style: TextStyle(color: palette.text),
                              decoration: InputDecoration(
                                hintText: 'Ask Weatherly...',
                                hintStyle: TextStyle(
                                  color: palette.text.withValues(alpha: 0.5),
                                ),
                                counterText: '',
                                filled: true,
                                fillColor: Colors.transparent,
                                border: InputBorder.none,
                                enabledBorder: InputBorder.none,
                                focusedBorder: InputBorder.none,
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 12,
                                ),
                              ),
                            ),
                          ),

                          const SizedBox(width: 8),

                          CircleAvatar(
                            radius: 23,
                            backgroundColor: palette.accent,
                            child: IconButton(
                              onPressed: loading ? null : () => sendMessage(),
                              icon: Icon(
                                Icons.send_rounded,
                                color: palette.isDark
                                    ? Colors.black87
                                    : Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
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
