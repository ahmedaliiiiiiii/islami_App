// lib/APIs/audio_player_service.dart
import 'package:audioplayers/audioplayers.dart';

class AudioPlayerService {
  final AudioPlayer _audioPlayer = AudioPlayer();

  String? _currentUrl;
  bool _isPlaying = false;
  int _retryCount = 0;
  static const int _maxRetries = 3;

  AudioPlayer get audioPlayer => _audioPlayer;

  Future<void> initialize() async {
    try {
      await _audioPlayer.setReleaseMode(ReleaseMode.stop);
      await _audioPlayer.setPlayerMode(PlayerMode.mediaPlayer);
      print('🎵 Audio service initialized');
    } catch (e) {
      print('❌ Error initializing audio: $e');
    }
  }

  Future<void> playRadio(String url) async {
    try {
      print('🎵 Playing radio: $url');

      // Stop current if different station
      if (_currentUrl != null && _currentUrl != url) {
        await _audioPlayer.stop();
        await Future.delayed(const Duration(milliseconds: 500));
      }

      _currentUrl = url;

      // Set source and play
      await _audioPlayer.setSource(UrlSource(url));
      await _audioPlayer.resume();

      _isPlaying = true;
      _retryCount = 0;

      print('✅ Radio started successfully');
    } catch (e) {
      _retryCount++;

      if (_retryCount <= _maxRetries) {
        print('🔄 Retrying... ($_retryCount/$_maxRetries)');
        await Future.delayed(const Duration(seconds: 2));
        return await playRadio(url);
      } else {
        _isPlaying = false;
        _currentUrl = null;
        print('❌ Failed to play radio after $_maxRetries attempts: $e');
        throw Exception('Failed to play station');
      }
    }
  }

  Future<void> stop() async {
    try {
      await _audioPlayer.stop();
      _isPlaying = false;
      _currentUrl = null;
      _retryCount = 0;
      print('⏹️ Radio stopped');
    } catch (e) {
      print('❌ Error stopping radio: $e');
      rethrow;
    }
  }

  Future<void> pause() async {
    try {
      await _audioPlayer.pause();
      _isPlaying = false;
      print('⏸️ Radio paused');
    } catch (e) {
      print('❌ Error pausing radio: $e');
      rethrow;
    }
  }

  bool get isPlaying => _isPlaying;
  String? get currentUrl => _currentUrl;

  void setOnPlayerStateChanged(Function(PlayerState) listener) {
    _audioPlayer.onPlayerStateChanged.listen(listener);
  }

  void dispose() {
    _audioPlayer.dispose();
  }
}

final audioPlayerService = AudioPlayerService();
