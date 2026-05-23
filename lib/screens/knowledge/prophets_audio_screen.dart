import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:just_audio/just_audio.dart';
import '../../app/theme.dart';
import '../../services/audio_service.dart';

class ProphetsAudioScreen extends StatefulWidget {
  const ProphetsAudioScreen({super.key});

  @override
  State<ProphetsAudioScreen> createState() => _ProphetsAudioScreenState();
}

class _ProphetsAudioScreenState extends State<ProphetsAudioScreen> {
  List<Map<String, dynamic>> _prophets = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      final String response = await rootBundle.loadString('assets/json/prophets_audio.json');
      final data = json.decode(response);
      final prophets = data['prophets'] as List? ?? [];
      setState(() {
        _prophets = prophets.cast<Map<String, dynamic>>();
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final audioPlaylist = _prophets.map((p) => AudioTrack(
      title: p['name'] ?? 'قصة نبي',
      artist: 'قصص الأنبياء',
      url: p['audioUrl'] ?? p['url'] ?? '',
    )).toList();

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('قصص الأنبياء'),
          centerTitle: true,
        ),
        body: _isLoading
            ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
            : _prophets.isEmpty
                ? const Center(child: Text('لا توجد قصص', style: TextStyle(color: AppColors.textMuted)))
                : StreamBuilder<PlayerState>(
                    stream: AppAudioService.playerStateStream,
                    builder: (context, stateSnap) {
                          final isPlaying = stateSnap.data?.playing ?? false;

                          return ListView.builder(
                            padding: const EdgeInsets.all(16),
                            itemCount: _prophets.length,
                            itemBuilder: (context, index) {
                              final prophet = _prophets[index];
                              final name = prophet['name'] ?? 'قصة ${index + 1}';
                              final url = prophet['audioUrl'] ?? prophet['url'] ?? '';
                              final isCurrent = AppAudioService.currentTrack?.url == url;
                              final isThisPlaying = isCurrent && isPlaying;

                              return Container(
                                margin: const EdgeInsets.only(bottom: 10),
                                child: ListTile(
                                  onTap: () {
                                    if (isThisPlaying) {
                                      AppAudioService.pause();
                                    } else if (isCurrent) {
                                      AppAudioService.play();
                                    } else {
                                      AppAudioService.playTrack(
                                        audioPlaylist[index],
                                        playlist: audioPlaylist,
                                      );
                                    }
                                  },
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                                  tileColor: isCurrent ? AppColors.primary.withValues(alpha: 0.1) : Theme.of(context).cardColor,
                                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                  leading: Container(
                                    width: 50,
                                    height: 50,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: isCurrent ? AppColors.primary : const Color(0xFF6366F1).withValues(alpha: 0.1),
                                    ),
                                    child: Icon(
                                      isThisPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                                      color: isCurrent ? Colors.white : const Color(0xFF6366F1),
                                      size: 28,
                                    ),
                                  ),
                                  title: Text(
                                    name,
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                      color: isCurrent ? AppColors.primary : null,
                                    ),
                                  ),
                                  subtitle: const Text('اضغط للاستماع', style: TextStyle(fontSize: 12, color: AppColors.textMuted)),
                                  trailing: isThisPlaying
                                      ? const Icon(Icons.equalizer_rounded, color: AppColors.primary)
                                      : Text('${index + 1}', style: const TextStyle(color: AppColors.textMuted, fontWeight: FontWeight.bold)),
                                ),
                              ).animate().fadeIn(delay: Duration(milliseconds: index.clamp(0, 20) * 30));
                            },
                          );
                    },
                  ),
      ),
    );
  }
}
