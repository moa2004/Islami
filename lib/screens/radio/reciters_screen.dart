import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:just_audio/just_audio.dart';
import '../../app/theme.dart';
import '../../services/audio_service.dart';

class RecitersScreen extends StatefulWidget {
  const RecitersScreen({super.key});

  @override
  State<RecitersScreen> createState() => _RecitersScreenState();
}

class _RecitersScreenState extends State<RecitersScreen> {
  List<dynamic> _reciters = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadReciters();
  }

  Future<void> _loadReciters() async {
    try {
      final String response = await rootBundle.loadString('assets/json/reciters.json');
      final data = json.decode(response);
      setState(() {
        _reciters = data;
        _isLoading = false;
      });
    } catch (e) {
      debugPrint('Error loading reciters: $e');
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(title: const Text('القراء'), centerTitle: true),
        body: _isLoading
            ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
            : GridView.builder(
                padding: const EdgeInsets.all(16),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2, childAspectRatio: 0.85,
                  crossAxisSpacing: 12, mainAxisSpacing: 12,
                ),
                itemCount: _reciters.length,
                itemBuilder: (context, index) {
                  final reciter = _reciters[index];
                  final image = reciter['image']?.toString();
                  return GestureDetector(
                    onTap: () => Navigator.push(context,
                      MaterialPageRoute(builder: (_) => ReciterPlaylistScreen(reciter: reciter))),
                    child: Container(
                      decoration: BoxDecoration(
                        color: Theme.of(context).cardColor,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: Theme.of(context).dividerColor),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 80, height: 80,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(color: AppColors.gold, width: 3),
                              image: image != null ? DecorationImage(image: AssetImage(image), fit: BoxFit.cover) : null,
                            ),
                            child: image == null ? const Icon(Icons.person, size: 40, color: AppColors.textMuted) : null,
                          ),
                          const SizedBox(height: 10),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            child: Text(reciter['name'] ?? '', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                              textAlign: TextAlign.center, maxLines: 2, overflow: TextOverflow.ellipsis),
                          ),
                          const SizedBox(height: 4),
                          Text(reciter['style'] ?? '', style: const TextStyle(fontSize: 10, color: AppColors.textMuted),
                            maxLines: 1, overflow: TextOverflow.ellipsis),
                        ],
                      ),
                    ).animate().fadeIn(delay: Duration(milliseconds: index * 20)).scale(),
                  );
                },
              ),
      ),
    );
  }
}

class ReciterPlaylistScreen extends StatefulWidget {
  final Map<String, dynamic> reciter;
  const ReciterPlaylistScreen({super.key, required this.reciter});

  @override
  State<ReciterPlaylistScreen> createState() => _ReciterPlaylistScreenState();
}

class _ReciterPlaylistScreenState extends State<ReciterPlaylistScreen> {
  late List<dynamic> _playlist;
  late List<AudioTrack> _audioTracks;

  @override
  void initState() {
    super.initState();
    _playlist = widget.reciter['playlist'] as List<dynamic>? ?? [];
    _audioTracks = _playlist.map((s) => AudioTrack(
      title: s['title'] ?? 'سورة',
      artist: widget.reciter['name'],
      url: s['url'] ?? '',
    )).toList();
  }

  void _onSurahTap(int index) async {
    final track = _audioTracks[index];
    final currentUrl = AppAudioService.currentTrack?.url;

    if (currentUrl == track.url && AppAudioService.isPlaying) {
      await AppAudioService.pause();
    } else if (currentUrl == track.url) {
      await AppAudioService.play();
    } else {
      await AppAudioService.playTrack(track, playlist: _audioTracks);
    }
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        body: CustomScrollView(
          slivers: [
            SliverAppBar(
              expandedHeight: 200,
              pinned: true,
              flexibleSpace: FlexibleSpaceBar(
                title: Text(widget.reciter['name'] ?? '', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                centerTitle: true,
                background: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [AppColors.primary.withValues(alpha: 0.8), isDark ? const Color(0xFF0a0a0a) : Colors.white],
                    ),
                  ),
                  child: Center(
                    child: Container(
                      width: 90, height: 90,
                      margin: const EdgeInsets.only(bottom: 20),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.gold, width: 3),
                        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.3), blurRadius: 15)],
                        image: widget.reciter['image'] != null
                            ? DecorationImage(image: AssetImage(widget.reciter['image']), fit: BoxFit.cover)
                            : null,
                      ),
                      child: widget.reciter['image'] == null
                          ? const Icon(Icons.person, size: 40, color: Colors.white)
                          : null,
                    ),
                  ),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: Text(
                  '${_playlist.length} سورة • ${widget.reciter['style'] ?? ''}',
                  style: const TextStyle(color: AppColors.textMuted, fontSize: 13),
                ),
              ),
            ),
            StreamBuilder<PlayerState>(
              stream: AppAudioService.playerStateStream,
              builder: (context, stateSnap) {
                final playing = stateSnap.data?.playing ?? false;
                final processing = stateSnap.data?.processingState ?? ProcessingState.idle;
                final currentUrl = AppAudioService.currentTrack?.url;

                return SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final surah = _playlist[index];
                      final url = surah['url'] ?? '';
                      final title = surah['title'] ?? 'سورة ${index + 1}';
                      final isCurrent = currentUrl == url;
                      final isThisPlaying = isCurrent && playing;
                      final isThisLoading = isCurrent && (processing == ProcessingState.loading || processing == ProcessingState.buffering);

                      return Container(
                        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
                        decoration: BoxDecoration(
                          color: isCurrent
                              ? AppColors.primary.withValues(alpha: 0.08)
                              : Theme.of(context).cardColor,
                          borderRadius: BorderRadius.circular(14),
                          border: isCurrent ? Border.all(color: AppColors.primary.withValues(alpha: 0.3)) : null,
                        ),
                        child: InkWell(
                          onTap: () => _onSurahTap(index),
                          borderRadius: BorderRadius.circular(14),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                            child: Row(
                              children: [
                                Container(
                                  width: 40, height: 40,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    gradient: isCurrent
                                        ? const LinearGradient(colors: [AppColors.primary, Color(0xFF2DD4BF)])
                                        : null,
                                    color: isCurrent ? null : (isDark ? const Color(0xFF1a1a1a) : const Color(0xFFF3F4F6)),
                                  ),
                                  child: Center(
                                    child: isThisLoading
                                        ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                                        : Icon(
                                            isThisPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                                            color: isCurrent ? Colors.white : AppColors.textMuted,
                                            size: 22,
                                          ),
                                  ),
                                ),
                                const SizedBox(width: 14),
                                Container(
                                  width: 32, height: 32,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(8),
                                    color: AppColors.primary.withValues(alpha: 0.1),
                                  ),
                                  child: Center(
                                    child: Text(
                                      '${index + 1}',
                                      style: TextStyle(
                                        color: isCurrent ? AppColors.primary : AppColors.textMuted,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 13,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    title,
                                    style: TextStyle(
                                      fontWeight: isCurrent ? FontWeight.bold : FontWeight.w500,
                                      fontSize: 16,
                                      color: isCurrent ? AppColors.primary : null,
                                    ),
                                  ),
                                ),
                                if (isThisPlaying)
                                  const Icon(Icons.equalizer_rounded, color: AppColors.primary, size: 22),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                    childCount: _playlist.length,
                  ),
                );
              },
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 100)),
          ],
        ),
      ),
    );
  }
}
