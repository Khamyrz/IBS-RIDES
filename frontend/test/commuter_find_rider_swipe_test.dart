import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/main.dart';
import 'package:lottie/lottie.dart';

Widget _buildSwipe({
  Brightness brightness = Brightness.light,
  bool busy = false,
  required VoidCallback onSwiped,
}) => MaterialApp(
  theme: appThemeFor(brightness),
  home: Scaffold(
    body: Center(
      child: SizedBox(
        width: 350,
        child: CommuterFindRiderSwipe(
          label: 'Find a Rider',
          instruction: 'Swipe to find a rider',
          completedLabel: 'Finding riders…',
          busy: busy,
          onSwiped: onSwiped,
        ),
      ),
    ),
  ),
);

void main() {
  testWidgets('swipe thumb loops Lottie and retains fallback on load failure', (
    tester,
  ) async {
    await tester.pumpWidget(_buildSwipe(onSwiped: () {}));
    await tester.pumpAndSettle();

    final thumb = find.byKey(const ValueKey('commuter-find-rider-swipe-thumb'));
    expect(
      find.descendant(
        of: thumb,
        matching: find.byKey(const ValueKey('swipe-lottie-animation')),
      ),
      findsOneWidget,
    );
    final animation = tester.widget<LottieBuilder>(
      find.byKey(const ValueKey('swipe-lottie-animation')),
    );
    expect(animation.repeat, isTrue);
    expect(animation.animate, isTrue);
    expect(
      find.descendant(
        of: thumb,
        matching: find.byIcon(Icons.arrow_forward_rounded),
      ),
      findsOneWidget,
    );
  });

  testWidgets('a deliberate swipe starts rider search', (tester) async {
    var started = 0;
    await tester.pumpWidget(_buildSwipe(onSwiped: () => started++));

    final control = find.byType(CommuterFindRiderSwipe);
    final thumb = find.byKey(const ValueKey('commuter-find-rider-swipe-thumb'));
    final travel =
        tester.getSize(control).width - tester.getSize(thumb).width - 12;
    await tester.dragFrom(tester.getCenter(thumb), Offset(travel, 0));
    await tester.pumpAndSettle();

    expect(started, 1);
    expect(find.text('Finding riders…'), findsOneWidget);
  });

  testWidgets('tap and incomplete swipe do not start search and reset', (
    tester,
  ) async {
    var started = 0;
    await tester.pumpWidget(_buildSwipe(onSwiped: () => started++));

    final control = find.byType(CommuterFindRiderSwipe);
    final thumb = find.byKey(const ValueKey('commuter-find-rider-swipe-thumb'));
    final initialLeft = tester.getRect(thumb).left;
    await tester.tap(control);
    expect(started, 0);

    await tester.dragFrom(tester.getCenter(thumb), const Offset(80, 0));
    await tester.pumpAndSettle();

    expect(started, 0);
    expect(tester.getRect(thumb).left, closeTo(initialLeft, 0.1));
  });

  testWidgets('the action remains labeled and visible in both themes', (
    tester,
  ) async {
    for (final brightness in [Brightness.light, Brightness.dark]) {
      await tester.pumpWidget(
        _buildSwipe(brightness: brightness, onSwiped: () {}),
      );

      expect(find.byType(CommuterFindRiderSwipe), findsOneWidget);
      expect(find.text('Find a Rider'), findsOneWidget);
      expect(find.text('Swipe to find a rider'), findsOneWidget);

      final label = tester.widget<Text>(find.text('Find a Rider'));
      expect(label.style?.color, isNotNull);
      expect(label.style?.color, isNot(Colors.transparent));
    }
  });

  testWidgets('busy state prevents swipe and exposes an accessible label', (
    tester,
  ) async {
    var started = 0;
    await tester.pumpWidget(_buildSwipe(busy: true, onSwiped: () => started++));

    final semanticsNodes = tester
        .widgetList<Semantics>(
          find.descendant(
            of: find.byType(CommuterFindRiderSwipe),
            matching: find.byType(Semantics),
          ),
        )
        .where((semantics) => semantics.properties.label == 'Find a Rider');
    expect(semanticsNodes, hasLength(1));
    expect(semanticsNodes.single.properties.enabled, isFalse);

    final thumb = find.byKey(const ValueKey('commuter-find-rider-swipe-thumb'));
    await tester.dragFrom(tester.getCenter(thumb), const Offset(255, 0));
    await tester.pumpAndSettle();

    expect(started, 0);
  });
}
