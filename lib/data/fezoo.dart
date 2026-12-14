import 'package:timezone/timezone.dart' as tz;

import '../controllers/invitation_controller.dart';
import '../models/invitation.dart';
import 'event_timezone.dart';

abstract final class Wedding {
  static const groom = 'Mohammed';
  static const bride = 'Hagar';
  static const names = '$groom & $bride';
  static const hall = 'قاعة لونا';
  static const address = 'صلاح سالم';
  static const time = String.fromEnvironment('FEZOO_TIME', defaultValue: '14:00'); // Cairo HH:mm
  static const rsvpUrl = String.fromEnvironment(
    'FEZOO_RSVP_URL',
    defaultValue: 'https://script.google.com/macros/s/'
        'AKfycbzAD4cC4HWQ7xnvVGJ9xEHuPReO-mnXuFXpHEkZ5Z16F2EY4fDS-16lKYKFjaDkZjPfwg/exec',
  );

  static tz.TZDateTime date(String clock) {
    final value = clock.isEmpty ? '00:00' : clock;
    if (!RegExp(r'^([01]\d|2[0-3]):[0-5]\d$').hasMatch(value)) {
      throw const FormatException('Use HH:mm for FEZOO_TIME');
    }
    final parts = value.split(':').map(int.parse).toList();
    return tz.TZDateTime(cairoTimeZone, 2027, 1, 8, parts.first, parts.last);
  }

  static final controller = InvitationController(
    invitation: Invitation(
      groom: groom,
      bride: bride,
      verse: '﴿ وَمِنْ آيَاتِهِ أَنْ خَلَقَ لَكُم مِّنْ أَنفُسِكُمْ أَزْوَاجًا لِّتَسْكُنُوا إِلَيْهَا وَجَعَلَ بَيْنَكُم مَّوَدَّةً وَرَحْمَةً ﴾',
      message: 'We would love to look up on our wedding day and see you there. '
          'Please join us as we celebrate the start of our life together.',
      eventDate: date(time),
      venueName: 'دار الأسلحة والذخيرة',
      mapUrl: Uri.parse('https://maps.app.goo.gl/E7dJ73EmrHyb54Wq6?g_st=awb'),
    ),
  );
}
