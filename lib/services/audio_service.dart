import 'package:flutter/services.dart';
import 'package:just_audio/just_audio.dart';

class AudioService {
  AudioService() : _player = AudioPlayer();

  final AudioPlayer _player;

  AudioPlayer get player => _player;

  Future<bool> setLoopingAsset(String assetPath) async {
    try {
      await rootBundle.load(assetPath);
      await _player.setAsset(assetPath);
      await _player.setLoopMode(LoopMode.one);
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<void> play() => _player.play();

  Future<void> pause() => _player.pause();

  Future<void> stop() async {
    await _player.stop();
    await _player.seek(Duration.zero);
  }

  Future<void> seek(Duration position) => _player.seek(position);

  Future<void> dispose() => _player.dispose();
}
