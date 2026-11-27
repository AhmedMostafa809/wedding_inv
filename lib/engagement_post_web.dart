import 'dart:js_interop';

import 'package:web/web.dart' as web;

Future<void> postAttendance(Uri endpoint, String body) async {
  final headers = web.Headers()
    ..set('Content-Type', 'application/x-www-form-urlencoded');
  await web.window
      .fetch(
        endpoint.toString().toJS,
        web.RequestInit(
          method: 'POST',
          mode: 'no-cors',
          credentials: 'omit',
          headers: headers,
          body: body.toJS,
        ),
      )
      .toDart;
}
