import 'package:flutter/services.dart';

class InvitationMusic {
  static const _channel = MethodChannel('wedding_inv/invitation_music');
  Future<void> play() => _channel.invokeMethod<void>('play');
  Future<void> pause() => _channel.invokeMethod<void>('pause');
  void dispose() {
    _channel.invokeMethod<void>('release').catchError((Object _) {});
  }
}
