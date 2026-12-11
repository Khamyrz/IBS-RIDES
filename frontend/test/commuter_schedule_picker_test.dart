import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/main.dart';

Widget _buildScheduleHost({
  required DateTime initialPickup,
  required ValueChanged<DateTime> onConfirm,
  ValueChanged<DateTime?>? onClosed,
  bool isEditing = true,
}) => MaterialApp(
  theme: appThemeFor(Brightness.light),
  home: Scaffold(
    body: Builder(
      builder: (context) => Center(
        child: FilledButton(
          onPressed: () async {
            final result = await showModalBottomSheet<DateTime>(
              context: context,
              isScrollControlled: true,
              useSafeArea: true,
              builder: (sheetContext) => CommuterSchedulePickerSheet(
                initialPickup: initialPickup,
                isEditing: isEditing,
                onConfirm: (pickup) => Navigator.of(sheetContext).pop(pickup),
              ),
            );
            onClosed?.call(result);
            if (result != null) onConfirm(result);
          },
          child: const Text('Open scheduler'),
        ),
      ),
    ),
  ),
);

void main() {
  testWidgets('keeps an existing local date and time selected for editing', (
    tester,
  ) async {
    final date = DateTime.now().add(const Duration(days: 2));
    final initial = DateTime(date.year, date.month, date.day, 13, 15);
    DateTime? confirmed;
    await tester.pumpWidget(
      _buildScheduleHost(
        initialPickup: initial,
        onConfirm: (pickup) => confirmed = pickup,
      ),
    );

    await tester.tap(find.text('Open scheduler'));
    await tester.pumpAndSettle();

    expect(
      find.byKey(const ValueKey('commuter-schedule-selection-summary')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('commuter-schedule-time-13-15')),
      findsOneWidget,
    );
    expect(find.text('Schedule a ride'), findsOneWidget);
    expect(find.text('Book up to 30 days ahead'), findsOneWidget);
    expect(find.text('Pickup window'), findsOneWidget);
    expect(find.text('Cancellation'), findsOneWidget);
    expect(
      tester
          .widget<FilledButton>(
            find.byKey(const ValueKey('commuter-schedule-confirm')),
          )
          .onPressed,
      isNotNull,
    );

    await tester.tap(find.byKey(const ValueKey('commuter-schedule-confirm')));
    await tester.pumpAndSettle();

    expect(
      confirmed,
      DateTime(initial.year, initial.month, initial.day, 13, 15),
    );
  });

  testWidgets('leaves state untouched on close', (tester) async {
    final date = DateTime.now().add(const Duration(days: 1));
    final initial = DateTime(date.year, date.month, date.day, 13, 30);
    DateTime? confirmed;
    DateTime? closedWith;
    await tester.pumpWidget(
      _buildScheduleHost(
        initialPickup: initial,
        onConfirm: (pickup) => confirmed = pickup,
        onClosed: (pickup) => closedWith = pickup,
      ),
    );

    await tester.tap(find.text('Open scheduler'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('commuter-schedule-time-pill')));
    await tester.pumpAndSettle();
    expect(find.text('Set pickup time'), findsNothing);
    expect(find.text('Update pickup time'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('commuter-schedule-close')));
    await tester.pumpAndSettle();

    expect(confirmed, isNull);
    expect(closedWith, isNull);
  });

  testWidgets('date pill advances the selected date without losing time', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    addTearDown(handle.dispose);

    final base = DateTime.now();
    final initial = DateTime(base.year, base.month, base.day + 1, 13, 15);
    DateTime? confirmed;
    await tester.pumpWidget(
      _buildScheduleHost(
        initialPickup: initial,
        onConfirm: (pickup) => confirmed = pickup,
      ),
    );

    await tester.tap(find.text('Open scheduler'));
    await tester.pumpAndSettle();

    final owner = tester.binding.pipelineOwner.semanticsOwner!;
    Future<void> advanceDate() async {
      final semantics = tester.getSemantics(
        find.byKey(const ValueKey('commuter-schedule-date-pill')),
      );
      owner.performAction(semantics.id, SemanticsAction.increase);
      await tester.pumpAndSettle();
    }

    await advanceDate();
    await advanceDate();

    await tester.tap(find.byKey(const ValueKey('commuter-schedule-confirm')));
    await tester.pumpAndSettle();

    final selectedDate = base.add(const Duration(days: 3));
    expect(
      confirmed,
      DateTime(selectedDate.year, selectedDate.month, selectedDate.day, 13, 15),
    );
  });

  testWidgets('short landscape sheet keeps choices usable without overflow', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(640, 360);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);

    final now = DateTime.now();
    DateTime? confirmed;

    await tester.pumpWidget(
      _buildScheduleHost(
        initialPickup: () {
          final date = now.add(const Duration(days: 1));
          return DateTime(date.year, date.month, date.day, 13, 15);
        }(),
        onConfirm: (pickup) => confirmed = pickup,
      ),
    );

    await tester.tap(find.text('Open scheduler'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Schedule a ride'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('commuter-schedule-date-pill')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('commuter-schedule-confirm')),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const ValueKey('commuter-schedule-time-pill')));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await tester.ensureVisible(
      find.byKey(const ValueKey('commuter-schedule-confirm')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('commuter-schedule-confirm')));
    await tester.pumpAndSettle();

    expect(confirmed?.hour, 13);
    expect(confirmed?.minute, 15);
  });
}
