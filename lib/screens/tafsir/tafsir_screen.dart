import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_animate/flutter_animate.dart';
import '../../app/theme.dart';

class TafsirScreen extends StatefulWidget {
  const TafsirScreen({super.key});

  @override
  State<TafsirScreen> createState() => _TafsirScreenState();
}

class _TafsirScreenState extends State<TafsirScreen> {
  int _selectedSurah = 1;
  int _selectedAyah = 1;
  String _selectedTafsir = 'ar.muyassar';
  String _tafsirText = '';
  String _ayahText = '';
  bool _isLoading = false;
  int _maxAyahs = 7;

  final List<Map<String, String>> tafsirEditions = [
    {'id': 'ar.muyassar', 'name': 'التفسير الميسر'},
    {'id': 'ar.jalalayn', 'name': 'تفسير الجلالين'},
    {'id': 'ar.ibnkathir', 'name': 'تفسير ابن كثير'},
    {'id': 'ar.baghawi', 'name': 'تفسير البغوي'},
    {'id': 'ar.tabari', 'name': 'تفسير الطبري'},
  ];

  final surahNames = [
    'الفاتحة', 'البقرة', 'آل عمران', 'النساء', 'المائدة', 'الأنعام', 'الأعراف',
    'الأنفال', 'التوبة', 'يونس', 'هود', 'يوسف', 'الرعد', 'إبراهيم', 'الحجر',
    'النحل', 'الإسراء', 'الكهف', 'مريم', 'طه', 'الأنبياء', 'الحج', 'المؤمنون',
    'النور', 'الفرقان', 'الشعراء', 'النمل', 'القصص', 'العنكبوت', 'الروم',
    'لقمان', 'السجدة', 'الأحزاب', 'سبأ', 'فاطر', 'يس', 'الصافات', 'ص',
    'الزمر', 'غافر', 'فصلت', 'الشورى', 'الزخرف', 'الدخان', 'الجاثية',
    'الأحقاف', 'محمد', 'الفتح', 'الحجرات', 'ق', 'الذاريات', 'الطور',
    'النجم', 'القمر', 'الرحمن', 'الواقعة', 'الحديد', 'المجادلة', 'الحشر',
    'الممتحنة', 'الصف', 'الجمعة', 'المنافقون', 'التغابن', 'الطلاق', 'التحريم',
    'الملك', 'القلم', 'الحاقة', 'المعارج', 'نوح', 'الجن', 'المزمل', 'المدثر',
    'القيامة', 'الإنسان', 'المرسلات', 'النبأ', 'النازعات', 'عبس', 'التكوير',
    'الانفطار', 'المطففين', 'الانشقاق', 'البروج', 'الطارق', 'الأعلى', 'الغاشية',
    'الفجر', 'البلد', 'الشمس', 'الليل', 'الضحى', 'الشرح', 'التين', 'العلق',
    'القدر', 'البينة', 'الزلزلة', 'العاديات', 'القارعة', 'التكاثر', 'العصر',
    'الهمزة', 'الفيل', 'قريش', 'الماعون', 'الكوثر', 'الكافرون', 'النصر',
    'المسد', 'الإخلاص', 'الفلق', 'الناس',
  ];

  final ayahCounts = [
    7, 286, 200, 176, 120, 165, 206, 75, 129, 109, 123, 111, 43, 52, 99,
    128, 111, 110, 98, 135, 112, 78, 118, 64, 77, 227, 93, 88, 69, 60,
    34, 30, 73, 54, 45, 83, 182, 88, 75, 85, 54, 53, 89, 59, 37, 35,
    38, 29, 18, 45, 60, 49, 62, 55, 78, 96, 29, 22, 24, 13, 14, 11,
    11, 18, 12, 12, 30, 52, 52, 44, 28, 28, 20, 56, 40, 31, 50, 40,
    46, 42, 29, 19, 36, 25, 22, 17, 19, 26, 30, 20, 15, 21, 11, 8,
    8, 19, 5, 8, 8, 11, 11, 8, 3, 9, 5, 4, 7, 3, 6, 3, 5, 4, 5, 6,
  ];

  Future<void> _loadTafsir() async {
    setState(() {
      _isLoading = true;
      _tafsirText = '';
      _ayahText = '';
    });

    try {
      final ayahFuture = http.get(
        Uri.parse('https://api.alquran.cloud/v1/ayah/$_selectedSurah:$_selectedAyah'),
      ).timeout(const Duration(seconds: 10));

      final tafsirFuture = http.get(
        Uri.parse('https://api.alquran.cloud/v1/ayah/$_selectedSurah:$_selectedAyah/$_selectedTafsir'),
      ).timeout(const Duration(seconds: 15));

      final results = await Future.wait([ayahFuture, tafsirFuture]);

      String ayah = '';
      if (results[0].statusCode == 200) {
        final ayahData = jsonDecode(results[0].body);
        ayah = ayahData['data']['text'] ?? '';
      }

      String tafsir = 'لا يوجد تفسير لهذه الآية';
      if (results[1].statusCode == 200) {
        final tafsirData = jsonDecode(results[1].body);
        if (tafsirData['data'] != null && tafsirData['data']['text'] != null) {
          tafsir = tafsirData['data']['text'];
        }
      }

      setState(() {
        _ayahText = ayah;
        _tafsirText = tafsir;
        _isLoading = false;
      });
    } catch (_) {
      setState(() {
        _tafsirText = 'تعذر الاتصال. تحقق من الإنترنت.';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        appBar: AppBar(
          title: const Text('التفسير'),
          centerTitle: true,
        ),
        body: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Theme.of(context).dividerColor),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('المفسر', style: TextStyle(fontSize: 13, color: AppColors.textMuted)),
                              const SizedBox(height: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12),
                                decoration: BoxDecoration(
                                  color: Theme.of(context).cardColor,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: Theme.of(context).dividerColor),
                                ),
                                child: DropdownButton<String>(
                                  value: _selectedTafsir,
                                  isExpanded: true,
                                  underline: const SizedBox.shrink(),
                                  dropdownColor: Theme.of(context).cardColor,
                                  items: tafsirEditions.map((t) {
                                    return DropdownMenuItem(
                                      value: t['id'],
                                      child: Text(t['name']!, style: const TextStyle(fontSize: 14)),
                                    );
                                  }).toList(),
                                  onChanged: (val) {
                                    if (val != null) {
                                      setState(() => _selectedTafsir = val);
                                    }
                                  },
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          flex: 2,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('السورة', style: TextStyle(fontSize: 13, color: AppColors.textMuted)),
                              const SizedBox(height: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12),
                                decoration: BoxDecoration(
                                  color: Theme.of(context).cardColor,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: Theme.of(context).dividerColor),
                                ),
                                child: DropdownButton<int>(
                                  value: _selectedSurah,
                                  isExpanded: true,
                                  underline: const SizedBox.shrink(),
                                  dropdownColor: Theme.of(context).cardColor,
                                  items: List.generate(114, (i) {
                                    return DropdownMenuItem(
                                      value: i + 1,
                                      child: Text('${i + 1}. ${surahNames[i]}', style: const TextStyle(fontSize: 14)),
                                    );
                                  }),
                                  onChanged: (val) {
                                    if (val != null) {
                                      setState(() {
                                        _selectedSurah = val;
                                        _maxAyahs = ayahCounts[val - 1];
                                        _selectedAyah = 1;
                                      });
                                    }
                                  },
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('الآية', style: TextStyle(fontSize: 13, color: AppColors.textMuted)),
                              const SizedBox(height: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12),
                                decoration: BoxDecoration(
                                  color: Theme.of(context).cardColor,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: Theme.of(context).dividerColor),
                                ),
                                child: DropdownButton<int>(
                                  value: _selectedAyah,
                                  isExpanded: true,
                                  underline: const SizedBox.shrink(),
                                  dropdownColor: Theme.of(context).cardColor,
                                  items: List.generate(_maxAyahs, (i) {
                                    return DropdownMenuItem(
                                      value: i + 1,
                                      child: Text('${i + 1}', style: const TextStyle(fontSize: 14)),
                                    );
                                  }),
                                  onChanged: (val) {
                                    if (val != null) setState(() => _selectedAyah = val);
                                  },
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _loadTafsir,
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        child: const Text('عرض التفسير', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Expanded(
                child: _isLoading
                    ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
                    : (_tafsirText.isEmpty && _ayahText.isEmpty)
                        ? Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.auto_stories_rounded, size: 64, color: AppColors.textMuted.withValues(alpha: 0.2)),
                                const SizedBox(height: 16),
                                const Text('اختر السورة والآية لعرض التفسير', style: TextStyle(color: AppColors.textMuted, fontSize: 16)),
                              ],
                            ),
                          )
                        : SingleChildScrollView(
                            physics: const BouncingScrollPhysics(),
                            child: Column(
                              children: [
                                if (_ayahText.isNotEmpty)
                                  Container(
                                    width: double.infinity,
                                    padding: const EdgeInsets.all(20),
                                    margin: const EdgeInsets.only(bottom: 12),
                                    decoration: BoxDecoration(
                                      color: AppColors.primary.withValues(alpha: 0.08),
                                      borderRadius: BorderRadius.circular(20),
                                      border: Border.all(color: AppColors.primary.withValues(alpha: 0.2)),
                                    ),
                                    child: Column(
                                      children: [
                                        Row(
                                          mainAxisAlignment: MainAxisAlignment.center,
                                          children: [
                                            const Icon(Icons.format_quote_rounded, color: AppColors.primary, size: 20),
                                            const SizedBox(width: 8),
                                            Text(
                                              'سورة ${surahNames[_selectedSurah - 1]} - الآية $_selectedAyah',
                                              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.primary),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 12),
                                        Text(
                                          _ayahText,
                                          style: const TextStyle(fontSize: 22, height: 2.0, fontWeight: FontWeight.w600, fontFamily: 'Amiri'),
                                          textAlign: TextAlign.center,
                                          textDirection: TextDirection.rtl,
                                        ),
                                      ],
                                    ),
                                  ).animate().fadeIn(duration: 300.ms),
                                if (_tafsirText.isNotEmpty)
                                  Container(
                                    width: double.infinity,
                                    padding: const EdgeInsets.all(20),
                                    decoration: BoxDecoration(
                                      color: Theme.of(context).cardColor,
                                      borderRadius: BorderRadius.circular(20),
                                      border: Border.all(color: Theme.of(context).dividerColor),
                                    ),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Container(
                                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                                              decoration: BoxDecoration(
                                                color: AppColors.primary.withValues(alpha: 0.1),
                                                borderRadius: BorderRadius.circular(8),
                                              ),
                                              child: Text(
                                                tafsirEditions.firstWhere((t) => t['id'] == _selectedTafsir)['name']!,
                                                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.primary),
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 16),
                                        Text(
                                          _tafsirText,
                                          style: const TextStyle(fontSize: 18, height: 2.0),
                                          textAlign: TextAlign.justify,
                                          textDirection: TextDirection.rtl,
                                        ),
                                      ],
                                    ),
                                  ).animate().fadeIn(delay: 100.ms, duration: 400.ms).slideY(begin: 0.05, end: 0),
                                const SizedBox(height: 100),
                              ],
                            ),
                          ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
