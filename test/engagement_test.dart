import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wedding_inv/engagement_app.dart';
import 'package:wedding_inv/engagement_rsvp.dart';

void main() {
  for (final attending in [true, false]) {
    testWidgets('Selecting attendance sends the response: $attending', (
      tester,
    ) async {
      final sent = <EngagementResponse>[];
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => TextButton(
              onPressed: () => showDialog<EngagementResponse>(
                context: context,
                builder: (_) => EngagementRsvpDialog(
                  send: (response) async {
                    sent.add(response);
                  },
                ),
              ),
              child: const Text('RSVP'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('RSVP'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), ' Guest ');
      await tester.pump();
      await tester.tap(
        find.text(attending ? 'I will attend' : "Sorry, I can't make it"),
      );
      await tester.pumpAndSettle();
      expect(sent, [(name: 'Guest', attending: attending)]);
      expect(find.byType(EngagementRsvpDialog), findsNothing);
    });
  }
  for (final size in [const Size(320, 568), const Size(1440, 900)]) {
    testWidgets('Opens the engagement invitation at $size', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = size;
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      await tester.pumpWidget(const EngagementApp());

      final open = find.byKey(const Key('open-engagement'));
      expect(open, findsOneWidget);
      await tester.tap(open);
      await tester.pumpAndSettle();

      expect(find.text('Mohamed Khaled'), findsOneWidget);
      expect(find.text('Nada Ahmed'), findsOneWidget);
      expect(
        find.bySemanticsLabel('Friday, December 25, 2026'),
        findsOneWidget,
      );

      expect(find.text('GUESTBOOK'), findsNothing);

      final attendance = find.text('Confirm attendance');
      await tester.ensureVisible(attendance);
      await tester.tap(attendance);
      await tester.pumpAndSettle();

      expect(find.text('Confirm your attendance'), findsOneWidget);
      final attend = find.widgetWithText(OutlinedButton, 'I will attend');
      expect(tester.widget<OutlinedButton>(attend).onPressed, isNull);
      await tester.enterText(find.byType(TextField).last, 'Guest');
      await tester.pumpAndSettle();
      expect(tester.widget<OutlinedButton>(attend).onPressed, isNotNull);
      final uri = engagementFormUri((name: 'Ahmed & Co', attending: true));
      expect(uri.queryParameters['entry.27766311'], 'Ahmed & Co');
      expect(uri.queryParameters['entry.2049699402'], 'Yes');
      expect(tester.takeException(), isNull);
    });
  }
}
