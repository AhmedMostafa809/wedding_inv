import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import 'engagement_rsvp.dart';
import 'invitation_music_native.dart'
    if (dart.library.js_interop) 'invitation_music_web.dart';
import 'engagement_map_stub.dart'
    if (dart.library.js_interop) 'engagement_map_web.dart';

const _wine = Color(0xff55171c);
const _dark = Color(0xff370d13);
const _paper = Color(0xfffbf2e6);
const _gold = Color(0xffc79a57);
const _portrait = 'assets/photos/mohamed-nada-portrait.jpeg';
const _gallery = 'assets/photos/mohamed-nada-gallery.jpeg';
final _venue = Uri.parse('https://maps.google.com/?q=30.134445,31.345346');

class EngagementApp extends StatelessWidget {
  const EngagementApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Mohamed & Nada | Engagement',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      colorScheme: ColorScheme.fromSeed(seedColor: _wine, surface: _paper),
      fontFamily: 'CormorantGaramond',
      scaffoldBackgroundColor: _paper,
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: _wine,
          foregroundColor: _paper,
          textStyle: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
          padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 13),
        ),
      ),
    ),
    home: const _Invitation(),
  );
}

class _Invitation extends StatefulWidget {
  const _Invitation();

  @override
  State<_Invitation> createState() => _InvitationState();
}

class _InvitationState extends State<_Invitation> {
  bool _opened = false;
  final _music = InvitationMusic();
  bool _playing = false;
  bool _changingMusic = false;

  bool get _supportsMusic =>
      kIsWeb || defaultTargetPlatform == TargetPlatform.android;

  Future<void> _toggleMusic({bool opening = false}) async {
    if (_changingMusic || !_supportsMusic) return;
    setState(() => _changingMusic = true);
    try {
      if (_playing) {
        await _music.pause();
      } else {
        await _music.play();
      }
      if (mounted) setState(() => _playing = !_playing);
    } catch (_) {
      if (mounted && !opening) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Audio could not start. Tap play to retry.'),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _changingMusic = false);
    }
  }

  @override
  void dispose() {
    _music.dispose();
    super.dispose();
  }

  EngagementResponse? _localResponse;

  Future<void> _showAttendance() async {
    final response = await showDialog<EngagementResponse>(
      context: context,
      barrierDismissible: false,
      builder: (_) => EngagementRsvpDialog(response: _localResponse),
    );
    if (!mounted || response == null) return;
    _localResponse = response;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Thank you for sending your RSVP.')),
    );
  }

  Future<void> _openLink(Uri uri) async {
    final opened = await launchUrl(uri);
    if (!opened && mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Could not open the link.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final reduced = MediaQuery.disableAnimationsOf(context);
    return Scaffold(
      body: _opened ? _details() : _cover(reduced),
      floatingActionButton: _opened && _supportsMusic
          ? FloatingActionButton.small(
              backgroundColor: _wine,
              foregroundColor: _paper,
              tooltip: _playing ? 'Pause music' : 'Play music',
              onPressed: _changingMusic ? null : () => _toggleMusic(),
              child: Icon(
                _playing ? Icons.pause_rounded : Icons.music_note_rounded,
              ),
            )
          : null,
    );
  }

  Widget _cover(bool reduced) => DecoratedBox(
    key: const ValueKey('cover'),
    decoration: const BoxDecoration(
      gradient: RadialGradient(
        center: Alignment(-.15, -.25),
        radius: 1.15,
        colors: [Color(0xff721e24), _wine, _dark],
      ),
    ),
    child: Stack(
      fit: StackFit.expand,
      children: [
        if (reduced)
          const CustomPaint(painter: _Hearts(0))
        else
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: 1),
            duration: const Duration(seconds: 3),
            curve: Curves.easeOut,
            builder: (_, value, _) => CustomPaint(painter: _Hearts(value)),
          ),
        SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(18),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 560),
                child: SizedBox(
                  width: double.infinity,
                  child: _card(
                    color: _paper,
                    child: Stack(
                      children: [
                        const Positioned(
                          top: 12,
                          left: 0,
                          child: _Flowers(width: 115),
                        ),
                        const Positioned(
                          top: 12,
                          right: 0,
                          child: _Flowers(width: 115, flip: true),
                        ),
                        Center(
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(40, 28, 40, 34),
                            child: Column(
                              children: [
                                _seal(_wine, _paper),
                                const SizedBox(height: 18),
                                _text('Mohamed', 44, height: .92),
                                _text('&', 29, height: 1, script: true),
                                _text('Nada', 44, height: .92),
                                const SizedBox(height: 12),
                                _text('────  ❧  ────', 16),
                                const SizedBox(height: 7),
                                _text('December 25, 2026', 22),
                                const SizedBox(height: 13),
                                _text('Cordially invite you', 22),
                                const SizedBox(height: 19),
                                FilledButton(
                                  key: const Key('open-engagement'),
                                  onPressed: () {
                                    setState(() => _opened = true);
                                    _toggleMusic(opening: true);
                                  },
                                  child: const Text('Open'),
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
          ),
        ),
      ],
    ),
  );

  Widget _details() => SingleChildScrollView(
    key: const Key('engagement-scroll'),
    child: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 900),
        child: CustomPaint(
          painter: const _Stationery(),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 48),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 560),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _heading('Save the date'),
                      const SizedBox(height: 34),
                      const _Entrance(child: _Envelope()),
                      const SizedBox(height: 35),
                      _Entrance(
                        child: Column(
                          children: [
                            _text('Mohamed', 58, height: 1),
                            _text(
                              '&',
                              38,
                              color: const Color(0xffa57e66),
                              script: true,
                              height: .85,
                            ),
                            _text('Nada', 58, height: 1),
                          ],
                        ),
                      ),
                      const SizedBox(height: 32),
                      _card(
                        color: _wine,
                        child: Stack(
                          children: [
                            const Positioned(
                              top: 1,
                              right: 0,
                              child: _Flowers(width: 110, flip: true),
                            ),
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 22,
                                vertical: 36,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  _text('Mohamed Khaled', 43, color: _paper),
                                  _heading('Groom', color: _paper),
                                  const SizedBox(height: 14),
                                  _text('&', 39, color: _paper, script: true),
                                  _text('Nada Ahmed', 43, color: _paper),
                                  _heading('Bride', color: _paper),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 34),
                      _heading('Photo gallery'),
                      const SizedBox(height: 14),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(14),
                        child: Image.asset(
                          _gallery,
                          fit: BoxFit.contain,
                          cacheWidth: 900,
                          semanticLabel:
                              'Mohamed and Nada engagement gallery photo',
                        ),
                      ),
                      const SizedBox(height: 36),
                      _party(),
                      const SizedBox(height: 45),
                      _heading('Engagement party venue'),
                      const SizedBox(height: 13),
                      _card(
                        color: const Color(0xffeee3ce),
                        child: Padding(
                          padding: const EdgeInsets.all(25),
                          child: Column(
                            children: [
                              const Icon(
                                Icons.location_on_outlined,
                                color: _wine,
                                size: 38,
                              ),
                              _text('30.134445, 31.345346', 21),
                              if (kIsWeb) const _MapPreview(),
                              const SizedBox(height: 12),
                              FilledButton.icon(
                                key: const Key('engagement-directions'),
                                onPressed: () => _openLink(_venue),
                                icon: const Icon(Icons.near_me_outlined),
                                label: const Text('Get directions'),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 45),
                      _text('With love', 32, script: true),
                      const SizedBox(height: 22),
                      _text(
                        'Your presence would be the greatest gift we could receive!',
                        19,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );

  Widget _party() => _card(
    color: _wine,
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 35),
      child: Column(
        children: [
          _heading('Engagement party', color: _paper),
          const SizedBox(height: 12),
          const Icon(Icons.favorite_outline, color: _gold, size: 18),
          const SizedBox(height: 15),
          Semantics(
            label: 'Friday, December 25, 2026',
            child: ExcludeSemantics(
              child: Column(
                children: [
                  _heading('Friday', color: _paper),
                  const SizedBox(height: 10),
                  Wrap(
                    alignment: WrapAlignment.center,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 16,
                    children: [
                      _text('25', 54, color: _paper, height: 1),
                      Container(width: 1, height: 44, color: _gold),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _text('December', 20, color: _paper),
                          _text('2026', 22, color: _paper, height: 1),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          const _Calendar(),
          const SizedBox(height: 16),
          TextButton(
            onPressed: () => _openLink(
              Uri.https('calendar.google.com', '/calendar/render', {
                'action': 'TEMPLATE',
                'text': 'Mohamed & Nada’s Engagement',
                'dates': '20261225/20261226',
                'location': _venue.toString(),
              }),
            ),
            style: TextButton.styleFrom(foregroundColor: _paper),
            child: const Text(
              'Add to calendar',
              style: TextStyle(fontSize: 18, decoration: TextDecoration.none),
            ),
          ),
          const SizedBox(height: 8),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: _paper,
              foregroundColor: _wine,
            ),
            onPressed: _showAttendance,
            child: const Text('Confirm attendance'),
          ),
        ],
      ),
    ),
  );
}

Widget _text(
  String value,
  double size, {
  Color color = _wine,
  double? height,
  bool script = false,
}) => Text(
  value,
  textAlign: TextAlign.center,
  style: TextStyle(
    fontFamily: script ? 'GreatVibes' : null,
    color: color,
    fontSize: size,
    height: height,
  ),
);

Widget _heading(String value, {Color color = _wine}) => Text(
  value.toUpperCase(),
  textAlign: TextAlign.center,
  style: TextStyle(
    color: color,
    fontFamily: 'Montserrat',
    fontSize: 13,
    letterSpacing: 2.4,
    fontWeight: FontWeight.bold,
  ),
);

Widget _card({required Color color, required Widget child}) => DecoratedBox(
  decoration: BoxDecoration(
    color: color,
    borderRadius: BorderRadius.circular(12),
    border: Border.all(color: _gold.withValues(alpha: .42)),
    boxShadow: const [
      BoxShadow(
        color: Color(0x360e0404),
        blurRadius: 22,
        offset: Offset(0, 10),
      ),
    ],
  ),
  child: ClipRRect(borderRadius: BorderRadius.circular(12), child: child),
);

Widget _seal(Color background, Color ink) => Container(
  width: 56,
  height: 56,
  decoration: BoxDecoration(
    color: background,
    shape: BoxShape.circle,
    border: Border.all(color: ink.withValues(alpha: .35)),
    boxShadow: const [
      BoxShadow(color: Color(0x460e0404), blurRadius: 12, offset: Offset(0, 4)),
    ],
  ),
  child: Icon(Icons.favorite, color: ink, size: 25),
);

class _Entrance extends StatelessWidget {
  const _Entrance({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return child;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 1, end: 0),
      duration: const Duration(milliseconds: 550),
      curve: Curves.easeOutCubic,
      child: RepaintBoundary(child: child),
      builder: (_, offset, child) =>
          Transform.translate(offset: Offset(0, offset * 16), child: child),
    );
  }
}

class _MapPreview extends StatefulWidget {
  const _MapPreview();

  @override
  State<_MapPreview> createState() => _MapPreviewState();
}

class _MapPreviewState extends State<_MapPreview> {
  bool _loaded = false;

  @override
  Widget build(BuildContext context) => _loaded
      ? engagementMap()
      : TextButton(
          onPressed: () => setState(() => _loaded = true),
          child: const Text('Show interactive map'),
        );
}

class _Envelope extends StatelessWidget {
  const _Envelope();

  @override
  Widget build(BuildContext context) => Center(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 460),
      child: AspectRatio(
        aspectRatio: 1,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final w = constraints.maxWidth;
            return Stack(
              children: [
                Positioned(
                  left: w * .05,
                  right: w * .05,
                  bottom: 0,
                  height: w * .79,
                  child: const CustomPaint(painter: _EnvelopePainter(false)),
                ),
                Positioned(
                  top: w * .05,
                  right: w * .1,
                  width: w * .56,
                  height: w * .67,
                  child: Transform.rotate(
                    angle: .15,
                    child: DecoratedBox(
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black26,
                            blurRadius: 9,
                            offset: Offset(2, 4),
                          ),
                        ],
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(6),
                        child: Image.asset(
                          _portrait,
                          fit: BoxFit.cover,
                          cacheWidth: 480,
                          semanticLabel: 'Mohamed and Nada portrait',
                        ),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: 0,
                  left: w * .04,
                  child: _Flowers(width: w * .34),
                ),
                Positioned(
                  left: w * .05,
                  right: w * .05,
                  bottom: 0,
                  height: w * .51,
                  child: Image.asset(
                    'assets/stationery/sealed-pocket.png',
                    fit: BoxFit.fill,
                    excludeFromSemantics: true,
                  ),
                ),
              ],
            );
          },
        ),
      ),
    ),
  );
}

class _EnvelopePainter extends CustomPainter {
  const _EnvelopePainter(this.front);
  final bool front;

  @override
  void paint(Canvas canvas, Size size) {
    final Size(:width, :height) = size;
    final path = Path()..moveTo(0, front ? 0 : height * .4);
    if (front) {
      path
        ..lineTo(width * .34, height * .51)
        ..lineTo(width * .66, height * .51)
        ..lineTo(width, 0);
    } else {
      path
        ..lineTo(width * .47, 0)
        ..quadraticBezierTo(width * .5, -8, width * .54, 0)
        ..lineTo(width, height * .4);
    }
    path
      ..lineTo(width, height)
      ..lineTo(0, height)
      ..close();
    canvas.drawPath(
      path,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xff842b37), _wine, _dark],
        ).createShader(Offset.zero & size),
    );
    if (front) {
      final seam = Path()
        ..moveTo(0, height)
        ..lineTo(width * .34, height * .51)
        ..lineTo(width * .66, height * .51)
        ..lineTo(width, height);
      canvas.drawPath(
        seam,
        Paint()
          ..color = const Color(0xffa65d62)
          ..style = PaintingStyle.stroke,
      );
    }
  }

  @override
  bool shouldRepaint(_EnvelopePainter oldDelegate) =>
      front != oldDelegate.front;
}

class _Calendar extends StatelessWidget {
  const _Calendar();

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 365),
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: _paper,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            _text('December 2026', 28, script: true),
            const Divider(color: _wine),
            Row(
              children: [
                for (final day in ['Mo', 'Tu', 'We', 'Th', 'Fr', 'Sa', 'Su'])
                  Expanded(child: _text(day, 14)),
              ],
            ),
            const Divider(color: _wine),
            for (var week = 0; week < 5; week++)
              Row(
                children: [
                  for (var column = 0; column < 7; column++)
                    Expanded(child: _day(week * 7 + column)),
                ],
              ),
          ],
        ),
      ),
    ),
  );

  Widget _day(int day) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 5),
    child: day == 25
        ? Semantics(
            label: 'December 25, engagement day',
            child: ExcludeSemantics(
              child: Stack(
                alignment: Alignment.center,
                children: [
                  const Icon(Icons.favorite, color: _wine, size: 30),
                  _text('25', 14, color: _paper),
                ],
              ),
            ),
          )
        : _text(day > 0 && day <= 31 ? '$day' : '', 16),
  );
}

class _Flowers extends StatelessWidget {
  const _Flowers({required this.width, this.flip = false});
  final double width;
  final bool flip;

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: Transform.flip(
      flipX: flip,
      child: Image.asset(
        'assets/stationery/peonies.png',
        width: width,
        height: width * 1.85,
        fit: BoxFit.contain,
        excludeFromSemantics: true,
      ),
    ),
  );
}

class _Hearts extends CustomPainter {
  const _Hearts(this.progress);
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final random = math.Random(72);
    for (var i = 0; i < 16; i++) {
      final x = random.nextDouble() * size.width;
      final y = random.nextDouble() * size.height - progress * (12 + i * 2);
      final scale = 5 + random.nextDouble() * 5;
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate((i % 5 - 2) * .25);
      canvas.scale(scale);
      final heart = Path()
        ..moveTo(0, .84)
        ..cubicTo(-1.8, -.2, -.55, -1.25, 0, -.56)
        ..cubicTo(.55, -1.25, 1.8, -.2, 0, .84)
        ..close();
      canvas.drawPath(
        heart,
        Paint()..color = (i.isEven ? _gold : _paper).withValues(alpha: .23),
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_Hearts oldDelegate) => progress != oldDelegate.progress;
}

class _Stationery extends CustomPainter {
  const _Stationery();

  @override
  void paint(Canvas canvas, Size size) {
    final random = math.Random(25);
    final grain = Paint()..color = const Color(0x10966c40);
    for (var i = 0; i < 500; i++) {
      canvas.drawCircle(
        Offset(
          random.nextDouble() * size.width,
          random.nextDouble() * size.height,
        ),
        random.nextDouble() * .75,
        grain,
      );
    }
    final ink = Paint()
      ..color = const Color(0x1457171c)
      ..style = PaintingStyle.stroke;
    for (var y = 490.0; y < size.height; y += 1150) {
      final w = size.width;
      final roof = Path()
        ..moveTo(0, y + 150)
        ..lineTo(w * .42, y)
        ..lineTo(w, y + 130)
        ..lineTo(w, y + 145)
        ..lineTo(w * .42, y + 16)
        ..lineTo(0, y + 165)
        ..close();
      canvas.drawPath(roof, ink);
      for (var i = 0; i < 10; i++) {
        final x = i * w / 9;
        final top = y + 130 + (x - w * .42).abs() * .15;
        final arch = Path()
          ..moveTo(x - w * .027, y + 435)
          ..lineTo(x - w * .027, top + 28)
          ..quadraticBezierTo(x, top - 25, x + w * .027, top + 28)
          ..lineTo(x + w * .027, y + 435)
          ..close();
        canvas.drawPath(arch, ink);
      }
      for (var step = 0; step < 7; step++) {
        final line = y + 435 + step * 6;
        canvas.drawLine(Offset(0, line), Offset(w, line), ink);
      }
    }
  }

  @override
  bool shouldRepaint(_Stationery oldDelegate) => false;
}
