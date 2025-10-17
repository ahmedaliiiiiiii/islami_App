// lib/APIs/audio_manager.dart
import 'package:flutter/material.dart';

class AudioManager extends ChangeNotifier {
  static final AudioManager _instance = AudioManager._internal();
  factory AudioManager() => _instance;
  AudioManager._internal();

  bool _isPlaying = false;
  String? _currentRadioName;
  String? _currentRadioUrl;

  bool get isPlaying => _isPlaying;
  String? get currentRadioName => _currentRadioName;
  String? get currentRadioUrl => _currentRadioUrl;

  void updateRadioState({
    required bool isPlaying,
    String? radioName,
    String? radioUrl,
  }) {
    _isPlaying = isPlaying;
    _currentRadioName = radioName;
    _currentRadioUrl = radioUrl;
    notifyListeners();
  }

  void stopRadio() {
    _isPlaying = false;
    _currentRadioName = null;
    _currentRadioUrl = null;
    notifyListeners();
  }
}

final audioManager = AudioManager();
