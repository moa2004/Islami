import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:just_audio/just_audio.dart';
import '../../app/theme.dart';
import '../../services/audio_service.dart';

class ShaarawiScreen extends StatefulWidget {
  const ShaarawiScreen({super.key});

  @override
  State<ShaarawiScreen> createState() => _ShaarawiScreenState();
}

class _ShaarawiScreenState extends State<ShaarawiScreen> {
  List<Map<String, dynamic>> _surahs = [];
  bool _isLoading = true;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      final String response = await rootBundle.loadString('assets/json/shaarawi_tafsir.json');
      final data = json.decode(response);
      final surahs = data['surahs'] as List? ?? [];
      setState(() {
        _surahs = surahs.cast<Map<String, dynamic>>();
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _searchQuery.isEmpty
        ? _surahs
        : _surahs.where((s) {
            final name = s['name']?.toString().toLowerCase() ?? '';
            return name.contains(_searchQuery.toLowerCase());
          }).toList();

    final audioPlaylist = _surahs.map((s) => AudioTrack(
      title: s['name'] ?? 'سورة',
      artist: 'الشيخ محمد متولي الشعراوي',
      url: s['audioUrl'] ?? s['url'] ?? '',
    )).toList();

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('تفسير الشعراوي'),
          centerTitle: true,
        ),
        body: _isLoading
            ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
            : Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: TextField(
                      onChanged: (v) => setState(() => _searchQuery = v),
                      decoration: InputDecoration(
                        hintText: 'بحث عن سورة...',
                        prefixIcon: const Icon(Icons.search_rounded),
                        filled: true,
                        fillColor: Theme.of(context).cardColor,
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
                      ),
                      textDirection: TextDirection.rtl,
                    ),
                  ),
                  Expanded(
                    child: StreamBuilder<PlayerState>(
                      stream: AppAudioService.playerStateStream,
                      builder: (context, stateSnap) {
                            final isPlaying = stateSnap.data?.playing ?? false;

                            return ListView.builder(
                              padding: const EdgeInsets.symmetric(horizontal: 16),
                              itemCount: filtered.length,
                              itemBuilder: (context, index) {
                                final surah = filtered[index];
                                final url = surah['audioUrl'] ?? surah['url'] ?? '';
                                final isCurrent = AppAudioService.currentTrack?.url == url;
                                final isThisPlaying = isCurrent && isPlaying;
                                final originalIndex = _surahs.indexOf(surah);

                                return Container(
                                  margin: const EdgeInsets.only(bottom: 8),
                                  child: ListTile(
                                    onTap: () {
                                      if (isThisPlaying) {
                                        AppAudioService.pause();
                                      } else if (isCurrent) {
                                        AppAudioService.play();
                                      } else {
                                        AppAudioService.playTrack(
                                          audioPlaylist[originalIndex],
                                          playlist: audioPlaylist,
                                        );
                                      }
                                    },
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                                    tileColor: isCurrent ? AppColors.primary.withValues(alpha: 0.1) : Theme.of(context).cardColor,
                                    leading: Container(
                                      width: 42,
                                      height: 42,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: isCurrent ? AppColors.primary : AppColors.primary.withValues(alpha: 0.1),
                                      ),
                                      child: Icon(
                                        isThisPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                                        color: isCurrent ? Colors.white : AppColors.primary,
                                      ),
                                    ),
                                    title: Text(
                                      surah['name'] ?? 'سورة',
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: isCurrent ? AppColors.primary : null,
                                      ),
                                    ),
                                    trailing: isThisPlaying
                                        ? const Icon(Icons.equalizer_rounded, color: AppColors.primary)
                                        : null,
                                  ),
                                ).animate().fadeIn(delay: Duration(milliseconds: index.clamp(0, 20) * 20));
                              },
                            );
                      },
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
