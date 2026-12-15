
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weatherly/screens/avatar_screen.dart';
import 'package:weatherly/widgets/layered_avatar.dart';

void main() {
  testWidgets('Avatar and wardrobe render correctly', (tester) async {
    SharedPreferences.setMockInitialValues({});

    tester.view.physicalSize = const Size(390, 760);
    tester.view.devicePixelRatio = 1.0;

    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const MaterialApp(
        home: AvatarScreen(),
      ),
    );

    await tester.pumpAndSettle();

    await tester.tap(find.text('Female').first);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('My Avatar'), findsOneWidget);
    expect(find.text('Save'), findsOneWidget);
    expect(find.byType(LayeredAvatar), findsOneWidget);
    expect(find.text('Body size'), findsOneWidget);
    expect(find.text('Height'), findsOneWidget);

    final avatarSize = tester.getSize(
      find.byType(LayeredAvatar),
    );

    debugPrint('Avatar dimensions: $avatarSize');

    expect(avatarSize.width, greaterThan(0));
    expect(avatarSize.height, greaterThan(0));

    debugPrint('Image widgets: ${find.byType(Image).evaluate().length}');

    expect(find.byType(Image), findsWidgets);
    expect(tester.takeException(), isNull);
  });
}
