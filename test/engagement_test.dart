import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:wedding_inv/data/fezoo.dart';
import 'package:wedding_inv/main.dart';
import 'package:wedding_inv/engagement_rsvp.dart';

void main() {
  setUpAll(() => initializeDateFormatting('en'));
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
  test('Cairo midnight, configurable time and expired countdown', () {
    expect(Wedding.date('').toUtc(), DateTime.utc(2027, 1, 7, 22));
    expect(Wedding.date('18:45').toUtc(), DateTime.utc(2027, 1, 8, 16, 45));
    expect(() => Wedding.date('25:00'), throwsFormatException);
    final wedding = Wedding.controller;
    expect(wedding.dateLabel, 'Friday, 8 January 2027');
    expect(wedding.remainingAt(wedding.venueDate.subtract(const Duration(seconds: 2))),
        const Duration(seconds: 2));
    expect(wedding.remainingAt(wedding.venueDate.add(const Duration(days: 1))),
        Duration.zero);
  });

  test('Only a matching sheet receipt confirms an RSVP', () async {
    const url = 'https://script.google.com/macros/s/test/exec';
    const guest = (name: 'أحمد & Co', attending: false);
    await expectLater(
      sendEngagementResponse(guest, url: ''),
      throwsFormatException,
    );
    String? receipt;
    for (final answer in [false, true]) {
      await sendEngagementResponse(
        (name: guest.name, attending: answer),
        url: url,
        post: (endpoint, body) async {
          expect(endpoint.toString(), url);
          final fields = Uri.splitQueryString(body);
          expect(fields['name'], guest.name);
          expect(fields['answer'], answer ? 'Yes' : 'No');
          receipt ??= fields['receipt'];
          expect(fields['receipt'], receipt);
          return jsonEncode({'saved': true, 'receipt': receipt});
        },
      );
    }
    await expectLater(
      sendEngagementResponse(
        guest,
        url: url,
        post: (_, _) async => '{"saved":true,"receipt":"wrong"}',
      ),
      throwsStateError,
    );
  });

  for (final size in [const Size(320, 568), const Size(768, 1024), const Size(1440, 900)]) {
    testWidgets('Wedding invitation opens the RSVP dialog at $size', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = size;
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      await tester.pumpWidget(const FezooApp());
      await tester.pumpAndSettle();
      final open = find.widgetWithText(TextButton, 'WEDDING DETAILS');
      await Scrollable.ensureVisible(tester.element(open), alignment: .5);
      await tester.pumpAndSettle();
      final offset = Scrollable.of(tester.element(open)).position;
      final before = offset.pixels;
      await tester.tap(open);
      await tester.pumpAndSettle();
      expect(offset.pixels, greaterThan(before));
      expect(find.bySemanticsLabel(Wedding.controller.dateLabel), findsOneWidget);
      final verse = find.textContaining('وَمِنْ آيَاتِهِ');
      expect(
        tester.widget<Text>(verse).data!.replaceAll('\u00a0', ' '),
        Wedding.controller.invitation.verse,
      );
      expect(tester.widget<Text>(verse).textDirection, TextDirection.rtl);
      expect(find.textContaining(Wedding.hall), findsOneWidget);
      final rsvp = find.text('RSVP');
      expect(find.text('2:00 PM · Cairo'), findsOneWidget);
      expect(find.byKey(const Key('infinity-memories')), findsOneWidget);
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
      await tester.pump();
      await tester.ensureVisible(rsvp);
      await tester.pumpAndSettle();
      await tester.tap(rsvp);
      await tester.pumpAndSettle();
      if (Wedding.rsvpUrl.isEmpty) {
        expect(find.textContaining('not open yet'), findsOneWidget);
        expect(find.byType(TextField), findsNothing);
      } else {
        final attend = find.widgetWithText(OutlinedButton, 'I will attend');
        expect(tester.widget<OutlinedButton>(attend).onPressed, isNull);
        await tester.enterText(find.byType(TextField), 'Guest');
        await tester.pumpAndSettle();
        expect(tester.widget<OutlinedButton>(attend).onPressed, isNotNull);
      }
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
    });
  }
}
