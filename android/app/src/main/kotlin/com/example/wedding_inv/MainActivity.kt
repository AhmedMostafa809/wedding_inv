package com.example.wedding_inv

import android.media.MediaPlayer
import io.flutter.FlutterInjector
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private var music: MediaPlayer? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "wedding_inv/invitation_music")
            .setMethodCallHandler { call, result ->
                try {
                    when (call.method) {
                        "play" -> {
                            val player = music ?: MediaPlayer().also { newPlayer ->
                                music = newPlayer
                                val key = FlutterInjector.instance().flutterLoader()
                                    .getLookupKeyForAsset("assets/audio/engagement-theme.mp3")
                                assets.openFd(key).use {
                                    newPlayer.setDataSource(it.fileDescriptor, it.startOffset, it.length)
                                }
                                newPlayer.isLooping = true
                                newPlayer.setVolume(.32f, .32f)
                                newPlayer.prepare()
                            }
                            player.start()
                        }
                        "pause" -> music?.let { if (it.isPlaying) it.pause() }
                        "release" -> { music?.release(); music = null }
                        else -> { result.notImplemented(); return@setMethodCallHandler }
                    }
                    result.success(null)
                } catch (error: Exception) {
                    music?.release()
                    music = null
                    result.error("playback", error.message, null)
                }
            }
    }

    override fun onDestroy() {
        music?.release()
        music = null
        super.onDestroy()
    }
}
