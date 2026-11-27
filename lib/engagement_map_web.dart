import 'package:flutter/widgets.dart';
import 'package:web/web.dart' as web;

Widget engagementMap() => const _VenueMap();

class _VenueMap extends StatelessWidget {
  const _VenueMap();

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 14),
    child: ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: AspectRatio(
        aspectRatio: 1.6,
        child: HtmlElementView.fromTagName(
          tagName: 'iframe',
          onElementCreated: _configureMap,
        ),
      ),
    ),
  );
}

void _configureMap(Object element) {
  final frame = element as web.HTMLIFrameElement;
  frame
    ..title = 'Engagement party venue on Google Maps'
    ..loading = 'lazy'
    ..src =
        'https://maps.google.com/maps?q=30.134445,31.345346&z=16&output=embed';
  frame.style
    ..width = '100%'
    ..height = '100%'
    ..border = '0';
}
