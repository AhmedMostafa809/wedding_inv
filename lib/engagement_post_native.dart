import 'dart:convert';
import 'dart:io';

Future<String> postAttendance(Uri endpoint, String body) async {
  final client = HttpClient()..connectionTimeout = const Duration(seconds: 12);
  try {
    final request = await client.postUrl(endpoint);
    request.headers.contentType = ContentType('application', 'x-www-form-urlencoded');
    request.write(body);
    var response = await request.close();
    // Apps Script ContentService redirects to a one-time download URL.
    if (response.statusCode == 302 || response.statusCode == 303) {
      final location = Uri.parse(response.headers.value('location')!);
      await response.drain<void>();
      if (location.scheme != 'https' || location.host != 'script.googleusercontent.com') {
        throw const HttpException('Unexpected RSVP redirect');
      }
      response = await (await client.getUrl(location)).close();
    }
    if (response.statusCode != HttpStatus.ok) {
      throw HttpException('RSVP service returned ${response.statusCode}');
    }
    return await utf8.decoder.bind(response).join();
  } finally {
    client.close(force: true);
  }
}
