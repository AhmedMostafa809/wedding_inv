import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data/fezoo.dart';
import '../engagement_rsvp.dart';
import '../theme/fezoo_style.dart';
import 'widgets/countdown.dart';
import 'widgets/infinity_memories.dart';
import 'widgets/scroll_reveal.dart';

class FezooInvitation extends StatefulWidget {
  const FezooInvitation({super.key});

  @override
  State<FezooInvitation> createState() => _FezooInvitationState();
}

class _FezooInvitationState extends State<FezooInvitation> {
  final _scroll = ScrollController();
  final _letter = GlobalKey();
  EngagementResponse? _response;

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _open() {
    Scrollable.ensureVisible(
      _letter.currentContext!,
      alignment: .14,
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : const Duration(milliseconds: 850),
      curve: Curves.easeInOutCubic,
    );
  }

  Future<void> _reply() async {
    final response = await showDialog<EngagementResponse>(
      context: context,
      barrierDismissible: false,
      builder: (_) => EngagementRsvpDialog(response: _response),
    );
    if (!mounted || response == null) return;
    setState(() => _response = response);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: DefaultTextStyle(
        style: Stationery.body,
        textAlign: TextAlign.center,
        child: LayoutBuilder(
          builder: (context, bounds) {
            final wide = bounds.maxWidth >= 600;
            final width = wide
                ? ((bounds.maxHeight - 132) / 1.5).clamp(396.0, 500.0)
                : bounds.maxWidth;
            return Stack(
              fit: StackFit.expand,
              children: [
                if (wide) const _Artwork(Stationery.palace, fit: BoxFit.cover),
                if (wide) const ColoredBox(color: Color(0x660f0906)),
                SafeArea(
                  child: SingleChildScrollView(
                    controller: _scroll,
                    child: Center(
                      child: Container(
                        width: width,
                        decoration: BoxDecoration(
                          color: Stationery.cocoa,
                          boxShadow: wide
                              ? const [BoxShadow(color: Colors.black54, blurRadius: 36)]
                              : null,
                        ),
                        child: Column(
                          children: [
                            ScrollReveal(
                              scrollController: _scroll,
                              child: _Cover(width: width, onOpen: _open),
                            ),
                            ScrollReveal(
                              key: _letter,
                              scrollController: _scroll,
                              child: Column(
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.fromLTRB(26, 8, 26, 32),
                                    child: Text(
                                      Wedding.controller.invitation.verse!.replaceAll(
                                        'مَّوَدَّةً وَرَحْمَةً ﴾',
                                        'مَّوَدَّةً\u00a0وَرَحْمَةً\u00a0﴾',
                                      ),
                                      semanticsLabel: Wedding.controller.invitation.verse,
                                      textDirection: TextDirection.rtl,
                                      textAlign: TextAlign.center,
                                      locale: const Locale('ar'),
                                      style: Stationery.arabic.copyWith(
                                        color: Stationery.ivory,
                                        fontSize: (width * .06).clamp(21.0, 26.0),
                                        height: 1.9,
                                      ),
                                    ),
                                  ),
                                  _Letter(width: width),
                                ],
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.fromLTRB(24, 36, 24, 40),
                              child: Column(
                                children: [
                                  Text('Until our wedding', style: Stationery.script.copyWith(fontSize: 40)),
                                  const SizedBox(height: 8),
                                  RepaintBoundary(
                                    child: WeddingCountdown(
                                      controller: Wedding.controller,
                                      accent: Stationery.gold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            ScrollReveal(
                              scrollController: _scroll,
                              child: _Venue(width: width),
                            ),
                            ScrollReveal(
                              scrollController: _scroll,
                              child: Padding(
                                padding: const EdgeInsets.fromLTRB(30, 46, 30, 56),
                                child: Column(
                                  children: [
                                    Text('Will you join us?', style: Stationery.script.copyWith(fontSize: 42)),
                                    const SizedBox(height: 12),
                                    Text(
                                      _response == null
                                          ? 'Please let us know if you can be there.'
                                          : 'Your RSVP has been saved. Thank you!',
                                    ),
                                    const SizedBox(height: 24),
                                    OutlinedButton(
                                      onPressed: _reply,
                                      child: Text(_response == null ? 'RSVP' : 'UPDATE RSVP'),
                                    ),
                                    const SizedBox(height: 32),
                                    Text(Wedding.names, style: Stationery.script.copyWith(fontSize: 34)),
                                  ],
                                ),
                              ),
                            ),
                            ColoredBox(
                              color: Stationery.ivory,
                              child: ListenableBuilder(
                                listenable: _scroll,
                                child: const InfinityMemories(),
                                builder: (context, child) => TickerMode(
                                  enabled: _scroll.hasClients &&
                                      _scroll.position.hasContentDimensions &&
                                      _scroll.position.extentAfter < 220,
                                  child: child!,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _Artwork extends StatelessWidget {
  const _Artwork(this.name, {this.fit = BoxFit.fill});
  final String name;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) => Image.network(
    Uri.base.resolve(name).toString(),
    excludeFromSemantics: true,
    fit: fit,
    errorBuilder: (_, error, stack) => const SizedBox.shrink(),
  );
}

class _Cover extends StatelessWidget {
  const _Cover({required this.width, required this.onOpen});
  final double width;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final names = Stationery.script.copyWith(fontSize: width * .143);
    return Column(
      children: [
        AspectRatio(
          aspectRatio: 2 / 3,
          child: Stack(
            fit: StackFit.expand,
            children: [
              const _Artwork(Stationery.cover),
              Positioned(
                top: width * .075,
                left: width * .08,
                right: width * .06,
                height: width * .39,
                child: Semantics(
                  header: true,
                  label: Wedding.names,
                  excludeSemantics: true,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Column(
                      children: [
                        Text('THE WEDDING OF', style: Stationery.caption.copyWith(fontSize: math.max(11, width * .026))),
                        SizedBox(height: width * .036),
                        Padding(
                          padding: EdgeInsets.only(right: width * .12),
                          child: Text(Wedding.groom, style: names),
                        ),
                        Padding(
                          padding: EdgeInsets.only(left: width * .27),
                          child: Text('& ${Wedding.bride}', style: names),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Text(Wedding.controller.shortDate, style: Stationery.body.copyWith(letterSpacing: 3)),
        const SizedBox(height: 12),
        TextButton(
          onPressed: onOpen,
          style: TextButton.styleFrom(
            foregroundColor: Stationery.ivory,
            textStyle: Stationery.caption,
            minimumSize: const Size(180, 52),
          ),
          child: const Column(
            children: [
              Text('WEDDING DETAILS'),
              SizedBox(height: 6),
              Icon(Icons.keyboard_arrow_down, color: Stationery.gold),
            ],
          ),
        ),
        const SizedBox(height: 28),
      ],
    );
  }
}

class _Letter extends StatelessWidget {
  const _Letter({required this.width});
  final double width;

  @override
  Widget build(BuildContext context) {
    final controller = Wedding.controller;
    return _Paper(
      image: Stationery.letter,
      width: width,
      padding: EdgeInsets.fromLTRB(width * .12, width * .18, width * .12, width * .21),
      children: [
        Text('Dear family & friends', style: Stationery.script.copyWith(fontSize: width * .085)),
        const SizedBox(height: 18),
        Text(controller.invitation.message, style: TextStyle(fontSize: math.max(19, width * .05))),
        const SizedBox(height: 20),
        Padding(
          padding: EdgeInsets.only(right: width * .12),
          child: Semantics(
            label: controller.dateLabel,
            excludeSemantics: true,
            child: Text(
              controller.dateLabel.replaceFirst(', ', '\n'),
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ),
        if (Wedding.time.isNotEmpty)
          Padding(
            padding: EdgeInsets.only(right: width * .12),
            child: Text('${controller.timeLabel} · Cairo'),
          ),
      ],
    );
  }
}

class _Venue extends StatelessWidget {
  const _Venue({required this.width});
  final double width;

  Future<void> _directions(BuildContext context) async {
    final uri = Wedding.controller.invitation.mapUrl;
    try {
      if (await launchUrl(uri, webOnlyWindowName: '_blank')) return;
    } catch (_) {
      // The guest can copy the link if their browser blocks a new tab.
    }
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: SelectableText(uri.toString(), style: const TextStyle(color: Colors.white))),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: const Color(0xffffeed9),
      child: DefaultTextStyle(
        textAlign: TextAlign.center,
        style: Stationery.body.copyWith(color: Stationery.ink),
        child: Column(
          children: [
            const SizedBox(height: 32),
            Text('The venue', style: Stationery.script.copyWith(fontSize: width * .115)),
            const SizedBox(height: 14),
            const AspectRatio(
              aspectRatio: 2.5,
              child: _Artwork(Stationery.garden),
            ),
            const SizedBox(height: 16),
            Directionality(
              textDirection: TextDirection.rtl,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  children: [
                    Text(
                      Wedding.hall,
                      style: Stationery.arabic.copyWith(fontSize: 36),
                    ),
                    Text(
                      '${Wedding.controller.invitation.venueName} · ${Wedding.address}',
                      style: Stationery.arabic.copyWith(fontSize: 22),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 22),
            FilledButton.icon(
              onPressed: () => _directions(context),
              icon: const Icon(Icons.directions_outlined, size: 22),
              label: const Text('GET DIRECTIONS'),
              style: FilledButton.styleFrom(
                backgroundColor: Stationery.cocoa,
                foregroundColor: Stationery.ivory,
                minimumSize: const Size(0, 52),
                padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 14),
                textStyle: Stationery.caption.copyWith(letterSpacing: 1.5),
              ),
            ),
            const SizedBox(height: 36),
          ],
        ),
      ),
    );
  }
}

// Let the paper grow with accessibility text sizes while reserving its full
// footprint before the image arrives.
class _Paper extends StatelessWidget {
  const _Paper({
    required this.image,
    required this.width,
    required this.padding,
    required this.children,
  });
  final String image;
  final double width;
  final EdgeInsets padding;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      Positioned.fill(
        child: ColoredBox(color: Stationery.ivory, child: _Artwork(image)),
      ),
      Container(
        constraints: BoxConstraints(minHeight: width),
        padding: padding,
        alignment: Alignment.center,
        child: DefaultTextStyle(
          style: Stationery.body.copyWith(color: Stationery.ink),
          textAlign: TextAlign.center,
          child: Column(mainAxisSize: MainAxisSize.min, children: children),
        ),
      ),
    ],
  );
}
