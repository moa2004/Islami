import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:just_audio/just_audio.dart';
import '../../app/theme.dart';
import '../../services/audio_service.dart';

class RadioScreen extends StatefulWidget {
  const RadioScreen({super.key});

  @override
  State<RadioScreen> createState() => _RadioScreenState();
}

class _RadioScreenState extends State<RadioScreen> {
  List<Map<String, dynamic>> _stations = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadStations();
  }

  Future<void> _loadStations() async {
    try {
      final String response = await rootBundle.loadString('assets/json/radios.json');
      final data = json.decode(response);
      if (data is List) {
        setState(() {
          _stations = data.cast<Map<String, dynamic>>();
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('الإذاعة'),
          centerTitle: true,
        ),
        body: _isLoading
            ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
            : _stations.isEmpty
                ? const Center(child: Text('لا توجد محطات', style: TextStyle(color: AppColors.textMuted)))
                : StreamBuilder<PlayerState>(
                    stream: AppAudioService.playerStateStream,
                    builder: (context, stateSnap) {
                          final isPlaying = stateSnap.data?.playing ?? false;
                          final isLoading = (stateSnap.data?.processingState == ProcessingState.loading ||
                              stateSnap.data?.processingState == ProcessingState.buffering);

                          return ListView.builder(
                            padding: const EdgeInsets.all(16),
                            itemCount: _stations.length,
                            itemBuilder: (context, index) {
                              final station = _stations[index];
                              final name = station['name'] ?? 'محطة ${index + 1}';
                              final url = station['url'] ?? '';
                              final isCurrent = AppAudioService.currentTrack?.url == url;
                              final isThisPlaying = isCurrent && isPlaying;
                              final isThisLoading = isCurrent && isLoading;

                              return Container(
                                margin: const EdgeInsets.only(bottom: 8),
                                child: ListTile(
                                  onTap: () {
                                    if (isThisPlaying) {
                                      AppAudioService.pause();
                                    } else if (isCurrent) {
                                      AppAudioService.play();
                                    } else {
                                      AppAudioService.playTrack(AudioTrack(
                                        title: name,
                                        artist: 'إذاعة القرآن',
                                        url: url,
                                      ));
                                    }
                                  },
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                                  tileColor: isCurrent ? AppColors.primary.withValues(alpha: 0.1) : Theme.of(context).cardColor,
                                  leading: Container(
                                    width: 48,
                                    height: 48,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: isCurrent ? AppColors.primary : AppColors.primary.withValues(alpha: 0.1),
                                    ),
                                    child: isThisLoading
                                        ? const Padding(
                                            padding: EdgeInsets.all(12),
                                            child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                                          )
                                        : Icon(
                                            isThisPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                                            color: isCurrent ? Colors.white : AppColors.primary,
                                          ),
                                  ),
                                  title: Text(
                                    name,
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: isCurrent ? AppColors.primary : null,
                                    ),
                                  ),
                                  trailing: isThisPlaying
                                      ? const Icon(Icons.equalizer_rounded, color: AppColors.primary)
                                      : const Icon(Icons.radio_rounded, color: AppColors.textMuted, size: 20),
                                ),
                              ).animate().fadeIn(delay: Duration(milliseconds: index * 30));
                            },
                          );
                    },
                  ),
      ),
    );
  }
}
