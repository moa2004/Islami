import 'dart:async';
import 'package:just_audio/just_audio.dart';
import 'package:flutter/foundation.dart';

class AudioTrack {
  final String title;
  final String? artist;
  final String url;
  final String? imageUrl;

  const AudioTrack({
    required this.title,
    this.artist,
    required this.url,
    this.imageUrl,
  });
}

class AppAudioService {
  static final AudioPlayer _player = AudioPlayer();
  static List<AudioTrack> _playlist = [];
  static int _currentIndex = -1;
  static AudioTrack? _currentTrack;
  static final _trackController = StreamController<AudioTrack?>.broadcast();

  static Future<void> initialize() async {
    _player.processingStateStream.listen((state) {
      if (state == ProcessingState.completed) {
        _onTrackCompleted();
      }
    });
  }

  static Future<void> _onTrackCompleted() async {
    if (_currentIndex < _playlist.length - 1) {
      await skipToNext();
    }
  }

  static Future<void> playTrack(AudioTrack track, {List<AudioTrack>? playlist}) async {
    if (playlist != null) {
      _playlist = playlist;
      _currentIndex = playlist.indexWhere((t) => t.url == track.url);
      if (_currentIndex < 0) _currentIndex = 0;
    } else {
      _playlist = [track];
      _currentIndex = 0;
    }
    _currentTrack = track;
    _trackController.add(track);

    try {
      debugPrint('[Audio] setUrl: ${track.url}');
      final dur = await _player.setUrl(track.url);
      debugPrint('[Audio] setUrl OK, duration=$dur');
      debugPrint('[Audio] calling play()...');
      await _player.play();
      debugPrint('[Audio] play() called, playing=${_player.playing}, pos=${_player.position}');
    } catch (e, st) {
      debugPrint('[Audio] ERROR: $e');
      debugPrint('[Audio] STACK: $st');
    }
  }

  static Future<void> play() async => await _player.play();
  static Future<void> pause() async => await _player.pause();

  static Future<void> stop() async {
    await _player.stop();
    _currentTrack = null;
    _playlist = [];
    _currentIndex = -1;
    _trackController.add(null);
  }

  static Future<void> seek(Duration position) async => await _player.seek(position);

  static Future<void> skipToNext() async {
    if (_currentIndex < _playlist.length - 1) {
      _currentIndex++;
      await playTrack(_playlist[_currentIndex], playlist: _playlist);
    }
  }

  static Future<void> skipToPrevious() async {
    if (_player.position.inSeconds > 3) {
      await _player.seek(Duration.zero);
      return;
    }
    if (_currentIndex > 0) {
      _currentIndex--;
      await playTrack(_playlist[_currentIndex], playlist: _playlist);
    }
  }

  static Stream<Duration> get positionStream => _player.positionStream;
  static Stream<Duration?> get durationStream => _player.durationStream;
  static Stream<Duration> get bufferedPositionStream => _player.bufferedPositionStream;
  static Stream<PlayerState> get playerStateStream => _player.playerStateStream;
  static Stream<AudioTrack?> get trackStream => _trackController.stream;

  static bool get isPlaying => _player.playing;
  static AudioTrack? get currentTrack => _currentTrack;
  static List<AudioTrack> get playlist => _playlist;
  static int get currentIndex => _currentIndex;
  static ProcessingState get processingState => _player.processingState;
}
