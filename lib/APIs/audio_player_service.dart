import 'package:audioplayers/audioplayers.dart';

class AudioPlayerService {
  final AudioPlayer _audioPlayer = AudioPlayer();
  String? _currentUrl;
  bool _isPlaying = false;

  AudioPlayer get audioPlayer => _audioPlayer;

  Future<void> playRadio(String url) async {
    try {
      if (_currentUrl == url && _isPlaying) {
        await _audioPlayer.pause();
        _isPlaying = false;
        return;
      }

      if (_currentUrl != null && _currentUrl != url) {
        await _audioPlayer.stop();
      }

      _currentUrl = url;
      await _audioPlayer.setSource(UrlSource(url));
      await _audioPlayer.resume();
      _isPlaying = true;
    } catch (e) {
      _isPlaying = false;
      _currentUrl = null;
      throw Exception('Failed to play radio: ${e.toString()}');
    }
  }

  Future<void> pause() async {
    try {
      await _audioPlayer.pause();
      _isPlaying = false;
    } catch (e) {
      // Handle error
    }
  }

  Future<void> stop() async {
    try {
      await _audioPlayer.stop();
      _isPlaying = false;
      _currentUrl = null;
    } catch (e) {
      // Handle error
    }
  }

  bool get isPlaying => _isPlaying;

  String? get currentUrl => _currentUrl;

  void dispose() {
    _audioPlayer.dispose();
  }
}

final audioPlayerService = AudioPlayerService();
