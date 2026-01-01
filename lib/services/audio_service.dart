import 'package:just_audio/just_audio.dart';
import 'package:audio_service/audio_service.dart';
import 'package:flutter/foundation.dart';

class AppAudioService {
  static AudioHandler? _audioHandler;

  static Future<void> initialize() async {
    if (_audioHandler != null) return;

    _audioHandler = await AudioService.init(
      builder: () => AppAudioHandler(),
      config: const AudioServiceConfig(
        androidNotificationChannelId: 'com.islamiguide.muslim_guide.audio',
        androidNotificationChannelName: 'القرآن الكريم',
        androidNotificationOngoing: true,
        androidStopForegroundOnPause: true,
      ),
    );
  }

  static Future<void> play(String url) async {
    await initialize();
    try {
      if (_audioHandler != null) {
        await _audioHandler!.playFromUri(Uri.parse(url));
      }
    } catch (e) {
      debugPrint('Error playing audio: $e');
    }
  }

  static Future<void> pause() async {
    await _audioHandler?.pause();
  }

  static Future<void> stop() async {
    await _audioHandler?.stop();
  }

  static Future<void> seek(Duration position) async {
    await _audioHandler?.seek(position);
  }

  static Stream<PlaybackState> get playbackStateStream =>
      _audioHandler?.playbackState ?? Stream.empty();

  static Stream<MediaItem?> get mediaItemStream =>
      _audioHandler?.mediaItem ?? Stream.empty();
}

class AppAudioHandler extends BaseAudioHandler {
  final _player = AudioPlayer();

  AppAudioHandler() {
    _player.playbackEventStream.map(_transformEvent).pipe(playbackState);
  }

  PlaybackState _transformEvent(PlaybackEvent event) {
    return PlaybackState(
      controls: [
        MediaControl.rewind,
        if (_player.playing) MediaControl.pause else MediaControl.play,
        MediaControl.stop,
        MediaControl.fastForward,
      ],
      systemActions: const {
        MediaAction.seek,
        MediaAction.seekForward,
        MediaAction.seekBackward,
      },
      androidCompactActionIndices: const [0, 1, 3],
      processingState: const {
        ProcessingState.idle: AudioProcessingState.idle,
        ProcessingState.loading: AudioProcessingState.loading,
        ProcessingState.buffering: AudioProcessingState.buffering,
        ProcessingState.ready: AudioProcessingState.ready,
        ProcessingState.completed: AudioProcessingState.completed,
      }[_player.processingState]!,
      playing: _player.playing,
      updatePosition: _player.position,
      bufferedPosition: _player.bufferedPosition,
      speed: _player.speed,
      queueIndex: event.currentIndex,
    );
  }

  @override
  Future<void> playFromUri(Uri uri, [Map<String, dynamic>? extras]) async {
    try {
      await _player.setUrl(uri.toString());

      // Update metadata for notification
      mediaItem.add(MediaItem(
        id: uri.toString(),
        album: 'Muslim Guide',
        title: 'القرآن الكريم',
        artUri: Uri.parse(
            'https://muslim-guide-nine.vercel.app/icons/icon-512x512.png'),
      ));

      await _player.play();
    } catch (e) {
      debugPrint('Error in playFromUri: $e');
    }
  }

  @override
  Future<void> play() => _player.play();

  @override
  Future<void> pause() => _player.pause();

  @override
  Future<void> stop() => _player.stop();

  @override
  Future<void> seek(Duration position) => _player.seek(position);
}
