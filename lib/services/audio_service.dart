import 'package:audioplayers/audioplayers.dart';

class AudioService {
  static final AudioPlayer _player = AudioPlayer();

  static bool soundEnabled = true;

  static Future<void> playCorrect() async {
    if (!soundEnabled) return;

    await _player.play(AssetSource('sounds/correct.wav'));
  }

  static Future<void> playIncorrect() async {
    if (!soundEnabled) return;

    await _player.play(AssetSource('sounds/incorrect.wav'));
  }

  static Future<void> playClick() async {
    if (!soundEnabled) return;

    await _player.play(AssetSource('sounds/click.wav'));
  }

  static Future<void> dispose() async {
    await _player.dispose();
  }
}
