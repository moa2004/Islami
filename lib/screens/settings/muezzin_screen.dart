import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:just_audio/just_audio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../app/theme.dart';
import '../../services/audio_service.dart';

class MuezzinScreen extends StatefulWidget {
  const MuezzinScreen({super.key});

  @override
  State<MuezzinScreen> createState() => _MuezzinScreenState();
}

class _MuezzinScreenState extends State<MuezzinScreen> {
  List<Map<String, dynamic>> _muezzins = [];
  bool _isLoading = true;
  int _selectedId = 1;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getInt('selected_muezzin') ?? 1;
    try {
      final raw = await rootBundle.loadString('assets/json/adhan_reciters.json');
      final data = json.decode(raw);
      if (data is List) {
        setState(() {
          _muezzins = data.cast<Map<String, dynamic>>();
          _selectedId = saved;
          _isLoading = false;
        });
      }
    } catch (_) {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _selectMuezzin(int id) async {
    await AppAudioService.stop();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('selected_muezzin', id);
    setState(() => _selectedId = id);
  }

  Future<void> _togglePreview(String name, String url) async {
    if (AppAudioService.currentTrack?.url == url && AppAudioService.isPlaying) {
      await AppAudioService.stop();
    } else {
      await AppAudioService.playTrack(AudioTrack(title: name, url: url));
    }
  }

  @override
  void dispose() {
    AppAudioService.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('اختيار المؤذن'),
          centerTitle: true,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_rounded),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        body: _isLoading
            ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
            : _muezzins.isEmpty
                ? const Center(
                    child: Text('لا يوجد مؤذنين', style: TextStyle(color: AppColors.textMuted)),
                  )
                : StreamBuilder<PlayerState>(
                    stream: AppAudioService.playerStateStream,
                    builder: (context, stateSnap) {
                      final isPlaying = stateSnap.data?.playing ?? false;
                      final isBuffering = stateSnap.data?.processingState == ProcessingState.loading ||
                          stateSnap.data?.processingState == ProcessingState.buffering;

                      return ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        physics: const BouncingScrollPhysics(),
                        itemCount: _muezzins.length,
                        itemBuilder: (context, index) {
                          final muezzin = _muezzins[index];
                          final id = muezzin['id'] as int;
                          final name = muezzin['name'] as String;
                          final url = muezzin['url'] as String;
                          final isSelected = id == _selectedId;
                          final isCurrent = AppAudioService.currentTrack?.url == url;
                          final isThisPlaying = isCurrent && isPlaying;
                          final isThisBuffering = isCurrent && isBuffering;

                          return GestureDetector(
                            onTap: () => _selectMuezzin(id),
                            child: Container(
                              margin: const EdgeInsets.only(bottom: 12),
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: isSelected ? const Color(0xFF06B6D4).withValues(alpha: 0.1) : theme.colorScheme.surface,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: isSelected ? const Color(0xFF06B6D4) : theme.dividerColor,
                                  width: 2,
                                ),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Row(
                                      children: [
                                        SizedBox(
                                          width: 24,
                                          height: 24,
                                          child: Radio<int>(
                                            value: id,
                                            groupValue: _selectedId,
                                            onChanged: (val) => _selectMuezzin(id),
                                            activeColor: const Color(0xFF06B6D4),
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Text(
                                            name,
                                            style: const TextStyle(
                                              fontWeight: FontWeight.w600,
                                              fontSize: 15,
                                              color: Colors.white,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  SizedBox(
                                    height: 32,
                                    child: OutlinedButton(
                                      onPressed: () => _togglePreview(name, url),
                                      style: OutlinedButton.styleFrom(
                                        backgroundColor: isThisPlaying ? const Color(0xFF06B6D4) : const Color(0xFF27272A),
                                        foregroundColor: Colors.white,
                                        side: BorderSide(color: isThisPlaying ? const Color(0xFF06B6D4) : const Color(0xFF3F3F46)),
                                        padding: const EdgeInsets.symmetric(horizontal: 16),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(100),
                                        ),
                                      ),
                                      child: isThisBuffering
                                          ? const SizedBox(
                                              width: 14,
                                              height: 14,
                                              child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                                            )
                                          : Text(
                                              isThisPlaying ? 'إيقاف' : 'استماع',
                                              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
                                            ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
      ),
    );
  }
}
