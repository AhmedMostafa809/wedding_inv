import 'dart:js_interop';

import 'package:web/web.dart' as web;

Future<String> postAttendance(Uri endpoint, String body) async {
  final headers = web.Headers()
    ..set('Content-Type', 'application/x-www-form-urlencoded');
  final response = await web.window
      .fetch(
        endpoint.toString().toJS,
        web.RequestInit(
          method: 'POST',
          credentials: 'omit',
          headers: headers,
          body: body.toJS,
        ),
      )
      .toDart;
  if (!response.ok) throw StateError('RSVP HTTP ${response.status}');
  return response.text().toDart.then((value) => value.toDart);
}
