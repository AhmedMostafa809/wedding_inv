import 'dart:js_interop';

import 'package:web/web.dart' as web;

class InvitationMusic {
  final _audio = web.HTMLAudioElement()
    ..src = Uri.base.resolve('assets/assets/audio/engagement-theme.mp3').toString()
    ..loop = true
    ..preload = 'none'
    ..volume = .32;

  Future<void> play() => _audio.play().toDart;
  Future<void> pause() async => _audio.pause();

  void dispose() {
    _audio.pause();
    _audio.removeAttribute('src');
    _audio.load();
  }
}
