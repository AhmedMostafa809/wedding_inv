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
    expect(Wedding.date('').toUtc(), DateTime.utc(2027, 1, 6, 22));
    expect(Wedding.date('18:45').toUtc(), DateTime.utc(2027, 1, 7, 16, 45));
    expect(() => Wedding.date('25:00'), throwsFormatException);
    final wedding = Wedding.controller;
    expect(wedding.dateLabel, 'Thursday, 7 January 2027');
    expect(wedding.remainingAt(wedding.venueDate.subtract(const Duration(seconds: 2))),
        const Duration(seconds: 2));
    expect(wedding.remainingAt(wedding.venueDate.add(const Duration(days: 1))),
        Duration.zero);
  });

  test('Wedding replies use only the configured destination', () {
    const guest = (name: 'أحمد & Co', attending: false);
    expect(() => engagementFormUri(guest, template: ''), throwsFormatException);
    final uri = engagementFormUri(guest, template:
        'https://docs.google.com/forms/d/e/test/viewform?entry.1=GUEST_NAME&entry.2=Yes');
    expect(uri.queryParameters, {'entry.1': guest.name, 'entry.2': 'No'});
    expect(shareReply(guest).queryParameters['text'], contains(Wedding.names));
  });

  for (final size in [const Size(320, 568), const Size(768, 1024), const Size(1440, 900)]) {
    testWidgets('Wedding invitation opens and accepts guest names at $size', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = size;
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      await tester.pumpWidget(const FezooApp());
      await tester.pumpAndSettle();
      final open = find.widgetWithText(TextButton, 'OPEN INVITATION');
      await Scrollable.ensureVisible(tester.element(open), alignment: .5);
      await tester.pumpAndSettle();
      final offset = Scrollable.of(tester.element(open)).position;
      final before = offset.pixels;
      await tester.tap(open);
      await tester.pumpAndSettle();
      expect(offset.pixels, greaterThan(before));
      expect(find.bySemanticsLabel(Wedding.controller.dateLabel), findsOneWidget);
      expect(find.textContaining(Wedding.hall), findsOneWidget);
      final rsvp = find.text('RSVP');
      await tester.ensureVisible(rsvp);
      await tester.pumpAndSettle();
      await tester.tap(rsvp);
      await tester.pumpAndSettle();
      final attend = find.widgetWithText(OutlinedButton, 'I will attend');
      expect(tester.widget<OutlinedButton>(attend).onPressed, isNull);
      await tester.enterText(find.byType(TextField), 'Guest');
      await tester.pumpAndSettle();
      expect(tester.widget<OutlinedButton>(attend).onPressed, isNotNull);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
    });
  }
}
