import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import '../../app/theme.dart';
import '../../services/audio_service.dart';

class MiniPlayer extends StatelessWidget {
  const MiniPlayer({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<AudioTrack?>(
      stream: AppAudioService.trackStream,
      builder: (context, trackSnap) {
        return StreamBuilder<PlayerState>(
          stream: AppAudioService.playerStateStream,
          builder: (context, stateSnap) {
            final track = AppAudioService.currentTrack;
            final state = stateSnap.data;
            final isPlaying = state?.playing ?? false;
            final processingState = state?.processingState ?? ProcessingState.idle;

            if (track == null || processingState == ProcessingState.idle) {
              return const SizedBox.shrink();
            }

            return GestureDetector(
              onTap: () => _showFullPlayer(context),
              child: Container(
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  border: Border(top: BorderSide(color: AppColors.primary.withValues(alpha: 0.3), width: 1)),
                  boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.2), blurRadius: 10, offset: const Offset(0, -3))],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    StreamBuilder<Duration>(
                      stream: AppAudioService.positionStream,
                      builder: (context, posSnap) {
                        return StreamBuilder<Duration?>(
                          stream: AppAudioService.durationStream,
                          builder: (context, durSnap) {
                            final position = posSnap.data ?? Duration.zero;
                            final duration = durSnap.data ?? Duration.zero;
                            final progress = duration.inMilliseconds > 0
                                ? (position.inMilliseconds / duration.inMilliseconds).clamp(0.0, 1.0)
                                : 0.0;
                            return LinearProgressIndicator(
                              value: progress,
                              backgroundColor: Theme.of(context).dividerColor,
                              valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primary),
                              minHeight: 3,
                            );
                          },
                        );
                      },
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      child: Row(
                        children: [
                          Container(
                            width: 42,
                            height: 42,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(10),
                              color: AppColors.primary.withValues(alpha: 0.1),
                            ),
                            child: const Icon(Icons.music_note_rounded, color: AppColors.primary, size: 22),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  track.title,
                                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  textDirection: TextDirection.rtl,
                                ),
                                if (track.artist != null)
                                  Text(
                                    track.artist!,
                                    style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    textDirection: TextDirection.rtl,
                                  ),
                              ],
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.skip_previous_rounded, size: 28),
                            onPressed: () => AppAudioService.skipToPrevious(),
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
                          ),
                          Container(
                            width: 42,
                            height: 42,
                            decoration: const BoxDecoration(shape: BoxShape.circle, color: AppColors.primary),
                            child: (processingState == ProcessingState.loading || processingState == ProcessingState.buffering)
                                ? const Padding(padding: EdgeInsets.all(10), child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                                : IconButton(
                                    icon: Icon(isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded, color: Colors.white, size: 24),
                                    onPressed: () => isPlaying ? AppAudioService.pause() : AppAudioService.play(),
                                    padding: EdgeInsets.zero,
                                  ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.skip_next_rounded, size: 28),
                            onPressed: () => AppAudioService.skipToNext(),
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
                          ),
                          IconButton(
                            icon: const Icon(Icons.close_rounded, size: 20, color: AppColors.textMuted),
                            onPressed: () => AppAudioService.stop(),
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _showFullPlayer(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const _FullPlayerSheet(),
    );
  }
}

class _FullPlayerSheet extends StatelessWidget {
  const _FullPlayerSheet();

  String _formatDuration(Duration d) {
    final h = d.inHours;
    final m = d.inMinutes.remainder(60);
    final s = d.inSeconds.remainder(60);
    if (h > 0) return '${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final track = AppAudioService.currentTrack;
    if (track == null) return const SizedBox.shrink();

    return Container(
      height: MediaQuery.of(context).size.height * 0.65,
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Column(
        children: [
          const SizedBox(height: 12),
          Container(width: 40, height: 4, decoration: BoxDecoration(color: AppColors.textMuted.withValues(alpha: 0.3), borderRadius: BorderRadius.circular(2))),
          const SizedBox(height: 30),
          Container(
            width: 140,
            height: 140,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              color: AppColors.primary.withValues(alpha: 0.1),
              boxShadow: [BoxShadow(color: AppColors.primary.withValues(alpha: 0.15), blurRadius: 30, spreadRadius: 5)],
            ),
            child: const Icon(Icons.music_note_rounded, color: AppColors.primary, size: 60),
          ),
          const SizedBox(height: 24),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 30),
            child: Text(
              track.title,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
              textDirection: TextDirection.rtl,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (track.artist != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(track.artist!, style: const TextStyle(fontSize: 16, color: AppColors.textMuted), textDirection: TextDirection.rtl),
            ),
          const SizedBox(height: 30),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: StreamBuilder<Duration>(
              stream: AppAudioService.positionStream,
              builder: (context, posSnap) {
                return StreamBuilder<Duration?>(
                  stream: AppAudioService.durationStream,
                  builder: (context, durSnap) {
                    final position = posSnap.data ?? Duration.zero;
                    final duration = durSnap.data ?? Duration.zero;
                    return Column(
                      children: [
                        SliderTheme(
                          data: SliderTheme.of(context).copyWith(
                            trackHeight: 4,
                            thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 7),
                            activeTrackColor: AppColors.primary,
                            inactiveTrackColor: AppColors.textMuted.withValues(alpha: 0.2),
                            thumbColor: AppColors.primary,
                          ),
                          child: Slider(
                            value: duration.inMilliseconds > 0
                                ? position.inMilliseconds.toDouble().clamp(0, duration.inMilliseconds.toDouble())
                                : 0,
                            max: duration.inMilliseconds > 0 ? duration.inMilliseconds.toDouble() : 1,
                            onChanged: (value) => AppAudioService.seek(Duration(milliseconds: value.toInt())),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(_formatDuration(position), style: const TextStyle(fontSize: 12, color: AppColors.textMuted)),
                              Text(_formatDuration(duration), style: const TextStyle(fontSize: 12, color: AppColors.textMuted)),
                            ],
                          ),
                        ),
                      ],
                    );
                  },
                );
              },
            ),
          ),
          const SizedBox(height: 16),
          StreamBuilder<PlayerState>(
            stream: AppAudioService.playerStateStream,
            builder: (context, snapshot) {
              final state = snapshot.data;
              final isPlaying = state?.playing ?? false;
              final isLoading = state?.processingState == ProcessingState.loading || state?.processingState == ProcessingState.buffering;

              return Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton(icon: const Icon(Icons.skip_previous_rounded, size: 36), onPressed: () => AppAudioService.skipToPrevious()),
                  const SizedBox(width: 16),
                  Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.primary,
                      boxShadow: [BoxShadow(color: AppColors.primary.withValues(alpha: 0.3), blurRadius: 15)],
                    ),
                    child: isLoading
                        ? const Padding(padding: EdgeInsets.all(16), child: CircularProgressIndicator(color: Colors.white, strokeWidth: 3))
                        : IconButton(
                            icon: Icon(isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded, color: Colors.white, size: 36),
                            onPressed: () => isPlaying ? AppAudioService.pause() : AppAudioService.play(),
                          ),
                  ),
                  const SizedBox(width: 16),
                  IconButton(icon: const Icon(Icons.skip_next_rounded, size: 36), onPressed: () => AppAudioService.skipToNext()),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
