import 'dart:io';

Future<void> postAttendance(Uri endpoint, String body) async {
  final client = HttpClient()..connectionTimeout = const Duration(seconds: 12);
  try {
    final request = await client.postUrl(endpoint);
    request.headers.contentType = ContentType(
      'application',
      'x-www-form-urlencoded',
    );
    request.write(body);
    final response = await request.close().timeout(const Duration(seconds: 15));
    await response.drain<void>();
    if (response.statusCode != HttpStatus.ok) {
      throw HttpException('RSVP service returned ${response.statusCode}');
    }
  } finally {
    client.close(force: true);
  }
}
