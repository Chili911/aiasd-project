import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../widgets/layered_avatar.dart';
import '../services/avatar_catalog.dart';

class AvatarScreen extends StatefulWidget {
  const AvatarScreen({super.key});

  @override
  State<AvatarScreen> createState() => _AvatarScreenState();
}

class _AvatarScreenState extends State<AvatarScreen> {
  bool loading = true;
  bool characterSelected = false;

  static const purple = Color(0xFFB995DF);
  static const panelColor = Color(0xEE493653);

  final Map<String, String> avatar = {
    'gender': 'Female',
    'body': 'Medium',
    'height': 'Medium',
    'outfit': 'casual',
  };

  @override
  void initState() {
    super.initState();
    loadAvatar();
  }

  Future<void> loadAvatar() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      characterSelected =
          prefs.getBool('weatherly_character_selected') ?? false;

      for (final key in avatar.keys) {
        avatar[key] = prefs.getString('weatherly_avatar_$key') ?? avatar[key]!;
      }

      if (!['Female', 'Male'].contains(avatar['gender'])) {
        avatar['gender'] = 'Female';
      }

      if (avatar['body'] == 'Broad') avatar['body'] = 'Full';

      if (!AvatarCatalog.bodySizes.contains(avatar['body'])) {
        avatar['body'] = 'Medium';
      }

      if (!AvatarCatalog.heights.contains(avatar['height'])) {
        avatar['height'] = 'Medium';
      }

      if (!AvatarCatalog.outfits(avatar['gender']!)
          .containsKey(avatar['outfit'])) {
        avatar['outfit'] = 'casual';
      }
    } catch (_) {
      // Keep default values if loading fails.
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  Future<void> saveAvatar() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      for (final entry in avatar.entries) {
        final saved = await prefs.setString(
          'weatherly_avatar_${entry.key}',
          entry.value,
        );

        if (!saved) throw Exception('Save failed');
      }

      await prefs.setBool('weatherly_character_selected', true);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Avatar saved successfully!')),
      );
    } catch (_) {
      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Could not save avatar.')));
    }
  }

  void chooseCharacter(String gender) {
    setState(() {
      if (avatar['gender'] != gender) {
        avatar['gender'] = gender;
        avatar['body'] = 'Medium';
        avatar['height'] = 'Medium';
        avatar['outfit'] = 'casual';
      }
    });
  }

  Widget panel(Widget child) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: panelColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: purple),
      ),
      child: child,
    );
  }

  Widget heading(String title) {
    return Text(
      title,
      style: const TextStyle(
        color: Colors.white,
        fontSize: 16,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  // Male and female selection cards.
  Widget characterCard(String gender) {
    final selected = avatar['gender'] == gender;

    return Expanded(
      child: GestureDetector(
        onTap: () => chooseCharacter(gender),
        child: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: panelColor,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: selected ? Colors.white : purple,
              width: selected ? 3 : 1,
            ),
          ),
          child: Column(
            children: [
              Image.asset(
                'assets/avatar/${gender.toLowerCase()}/default.png',
                height: 240,
                fit: BoxFit.contain,
              ),
              const SizedBox(height: 10),
              heading(gender),
              const SizedBox(height: 8),
              Icon(
                selected ? Icons.check_circle : Icons.radio_button_unchecked,
                color: purple,
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Initial character selection screen.
  Widget characterSelection() {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const Text(
              'Choose your avatar',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white,
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Select your character to get started',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white70),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                characterCard('Female'),
                const SizedBox(width: 12),
                characterCard('Male'),
              ],
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () {
                setState(() => characterSelected = true);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: purple,
                foregroundColor: Colors.black,
                minimumSize: const Size(220, 48),
              ),
              child: const Text('Continue'),
            ),
          ],
        ),
      ),
    );
  }

  // Body size and height selection buttons.
  Widget optionButtons(String key, List<String> values) {
    return Row(
      children: values.map((value) {
        final selected = avatar[key] == value;

        return Expanded(
          child: GestureDetector(
            onTap: () => setState(() => avatar[key] = value),
            child: Container(
              margin: const EdgeInsets.all(2),
              padding: const EdgeInsets.symmetric(vertical: 10),
              decoration: BoxDecoration(
                color: selected ? purple : const Color(0xFF705B83),
                borderRadius: BorderRadius.circular(8),
              ),
              child: SizedBox(
                height: 16,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    value,
                    style: TextStyle(
                      fontSize: 12,
                      color: selected ? Colors.black : Colors.white,
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  // Six existing outfits for the selected gender.
  Widget wardrobe() {
    final folder = avatar['gender']!.toLowerCase();

    const outfits = {
      'casual': 'Casual',
      'summer': 'Summer',
      'winter': 'Winter',
      'elegant': 'Elegant',
      'sporty': 'Sporty',
      'formal': 'Formal',
    };

    return panel(
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          heading('Wardrobe'),
          const SizedBox(height: 10),
          for (var i = 0; i < outfits.length; i += 2) ...[
            Row(
              children: [
                for (var j = i; j < i + 2; j++) ...[
                  if (j > i) const SizedBox(width: 6),
                  Expanded(
                    child: outfitCard(folder, outfits.entries.elementAt(j)),
                  ),
                ],
              ],
            ),
            if (i + 2 < outfits.length) const SizedBox(height: 6),
          ],
        ],
      ),
    );
  }

  Widget outfitCard(String folder, MapEntry<String, String> entry) {
    final selected = avatar['outfit'] == entry.key;
    return GestureDetector(
      onTap: () => setState(() => avatar['outfit'] = entry.key),
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFF9876B5) : const Color(0xFF705B83),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: selected ? Colors.white : purple,
            width: selected ? 2 : 1,
          ),
        ),
        child: Column(
          children: [
            Image.asset(
              'assets/avatar/$folder/outfits/${entry.key}.png',
              height: 82,
              fit: BoxFit.contain,
            ),
            Text(
              entry.value,
              style: const TextStyle(color: Colors.white, fontSize: 11),
            ),
          ],
        ),
      ),
    );
  }

  Widget bodyControls() {
    return panel(
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          heading('Body size'),
          optionButtons('body', AvatarCatalog.bodySizes),
          const SizedBox(height: 10),
          heading('Height'),
          optionButtons('height', AvatarCatalog.heights),
        ],
      ),
    );
  }

  Widget customizationScreen() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.hasBoundedWidth
            ? constraints.maxWidth
            : 390.0;
        final height = constraints.hasBoundedHeight
            ? constraints.maxHeight
            : 700.0;
        final contentWidth = (width - 28).clamp(0.0, 760.0).toDouble();
        final previewHeight = (height - 130).clamp(80.0, 800.0).toDouble();
        return Padding(
          padding: const EdgeInsets.all(10),
          child: Column(
            children: [
              Row(
                children: [
                  IconButton(
                    tooltip: 'Change character',
                    onPressed: () => setState(() => characterSelected = false),
                    icon: const Icon(Icons.arrow_back, color: Colors.white),
                  ),
                  const Expanded(
                    child: Text(
                      'My Avatar',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  SizedBox(
                    width: 80,
                    height: 44,
                    child: ElevatedButton(
                      onPressed: saveAvatar,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: purple,
                        foregroundColor: Colors.black,
                      ),
                      child: const Text('Save'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Expanded(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: contentWidth * 0.55,
                      child: SingleChildScrollView(
                        primary: false,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            SizedBox(
                              height: previewHeight,
                              child: LayeredAvatar(
                                gender: avatar['gender']!,
                                bodySize: avatar['body']!,
                                height: avatar['height']!,
                                outfit: avatar['outfit']!,
                              ),
                            ),
                            const SizedBox(height: 8),
                            panel(
                              Text(
                                AvatarCatalog.outfits(
                                      avatar['gender']!,
                                    )[avatar['outfit']] ??
                                    '',
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    SizedBox(
                      width: contentWidth * 0.45,
                      child: SingleChildScrollView(
                        primary: false,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            wardrobe(),
                            const SizedBox(height: 10),
                            bodyControls(),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF493653),
      body: CustomPaint(
        painter: const DressingRoomPainter(),
        child: SafeArea(
          child: SizedBox.expand(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 760),
                child: SizedBox(
                  width: double.infinity,
                  height: double.infinity,
                  child: loading
                      ? const Center(child: CircularProgressIndicator())
                      : characterSelected
                      ? customizationScreen()
                      : characterSelection(),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// Purple dressing room background.
class DressingRoomPainter extends CustomPainter {
  const DressingRoomPainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 400, size.height / 700);

    final paint = Paint();

    // Purple walls.
    paint.shader = const LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFF67517D), Color(0xFFB49ACB), Color(0xFF756087)],
    ).createShader(const Rect.fromLTWH(0, 0, 400, 700));

    canvas.drawRect(const Rect.fromLTWH(0, 0, 400, 700), paint);

    paint.shader = null;

    // Decorative wall panels.
    for (double x = 10; x < 400; x += 100) {
      paint.color = const Color(0xFFCCB8DE);
      paint.style = PaintingStyle.stroke;
      paint.strokeWidth = 2;

      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x, 80, 85, 430),
          const Radius.circular(12),
        ),
        paint,
      );
    }

    paint.style = PaintingStyle.fill;

    // Wooden floor.
    paint.color = const Color(0xFFA38AB1);

    canvas.drawRect(const Rect.fromLTWH(0, 530, 400, 170), paint);

    paint.color = const Color(0xFF826C92);
    paint.strokeWidth = 1;

    for (double x = -200; x < 600; x += 60) {
      canvas.drawLine(const Offset(200, 530), Offset(x, 700), paint);
    }

    for (double y = 550; y < 700; y += 35) {
      canvas.drawLine(Offset(0, y), Offset(400, y), paint);
    }

    // Arched window.
    final window = RRect.fromRectAndCorners(
      const Rect.fromLTWH(15, 95, 105, 310),
      topLeft: const Radius.circular(55),
      topRight: const Radius.circular(55),
    );

    paint.shader = const LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [Color(0xFF999FD9), Color(0xFFF4C9B9)],
    ).createShader(const Rect.fromLTWH(15, 95, 105, 310));

    canvas.drawRRect(window, paint);
    paint.shader = null;

    paint.color = const Color(0xFFE6D7EE);
    paint.style = PaintingStyle.stroke;
    paint.strokeWidth = 5;

    canvas.drawRRect(window, paint);

    canvas.drawLine(const Offset(67, 100), const Offset(67, 405), paint);

    for (double y = 180; y < 400; y += 75) {
      canvas.drawLine(Offset(15, y), Offset(120, y), paint);
    }

    paint.style = PaintingStyle.fill;

    // Curtains.
    for (int i = 0; i < 5; i++) {
      paint.color = i.isEven
          ? const Color(0xFF82679E)
          : const Color(0xFF9B80B3);

      final curtain = Path()
        ..moveTo(i * 8.0, 75)
        ..lineTo(i * 8.0 + 13, 75)
        ..quadraticBezierTo(i * 8.0 + 28, 240, i * 8.0 + 12, 420)
        ..lineTo(i * 8.0, 420)
        ..close();

      canvas.drawPath(curtain, paint);
    }

    // Illuminated mirror.
    final mirror = RRect.fromRectAndRadius(
      const Rect.fromLTWH(125, 110, 75, 360),
      const Radius.circular(38),
    );

    paint.color = const Color(0xFFFFE4C4);
    paint.maskFilter = const MaskFilter.blur(BlurStyle.normal, 12);

    canvas.drawRRect(mirror, paint);
    paint.maskFilter = null;

    paint.color = const Color(0xFFD4B5D8);
    canvas.drawRRect(mirror, paint);

    paint.color = const Color(0xFFFFE7C9);
    paint.style = PaintingStyle.stroke;
    paint.strokeWidth = 4;

    canvas.drawRRect(mirror, paint);
    paint.style = PaintingStyle.fill;

    // Circular rug.
    paint.color = const Color(0xFFC5AED8);

    canvas.drawOval(const Rect.fromLTWH(5, 565, 215, 100), paint);

    paint.style = PaintingStyle.stroke;
    paint.color = const Color(0xFFE5D2F1);
    paint.strokeWidth = 3;

    canvas.drawOval(const Rect.fromLTWH(14, 573, 197, 84), paint);

    canvas.drawOval(const Rect.fromLTWH(23, 580, 179, 70), paint);

    paint.style = PaintingStyle.fill;

    // Plant pot.
    paint.color = const Color(0xFFE1CDE5);

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(12, 475, 36, 55),
        const Radius.circular(8),
      ),
      paint,
    );

    // Plant leaves.
    for (int i = 0; i < 7; i++) {
      canvas.save();
      canvas.translate(30, 475);
      canvas.rotate((i - 3) * 0.28);

      paint.color = i.isEven
          ? const Color(0xFF587653)
          : const Color(0xFF79916B);

      canvas.drawOval(const Rect.fromLTWH(-9, -65, 18, 60), paint);

      canvas.restore();
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
