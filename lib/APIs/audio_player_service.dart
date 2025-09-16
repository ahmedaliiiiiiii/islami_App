// ignore_for_file: unused_import

import 'package:audioplayers/audioplayers.dart';
import 'package:just_audio/just_audio.dart' hide AudioPlayer, PlayerState;

class AudioPlayerService {
  final AudioPlayer _audioPlayer = AudioPlayer();
  String? _currentUrl;

  Future<void> playRadio(String url) async {
    if (_currentUrl == url && _audioPlayer.state == PlayerState.playing) {
      await _audioPlayer.pause();
      return;
    }

    _currentUrl = url;
    await _audioPlayer.stop();
    await _audioPlayer.play(UrlSource(url));
  }

  Future<void> stop() async {
    await _audioPlayer.stop();
    _currentUrl = null;
  }

  void dispose() {
    _audioPlayer.dispose();
  }
}

final audioPlayerService = AudioPlayerService();
