import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:http/http.dart' as http;
import '../../app/theme.dart';
import '../../app/routes.dart';
import '../../services/storage_service.dart';

class QuranScreen extends StatefulWidget {
  const QuranScreen({super.key});
  @override
  State<QuranScreen> createState() => _QuranScreenState();
}

class _QuranScreenState extends State<QuranScreen> with SingleTickerProviderStateMixin {
  final TextEditingController _searchController = TextEditingController();
  late TabController _tabController;
  List<Map<String, dynamic>> _surahs = [];
  List<Map<String, dynamic>> _filteredSurahs = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadSurahs();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  static const _surahNames = ['الفاتحة','البقرة','آل عمران','النساء','المائدة','الأنعام','الأعراف','الأنفال','التوبة','يونس','هود','يوسف','الرعد','إبراهيم','الحجر','النحل','الإسراء','الكهف','مريم','طه','الأنبياء','الحج','المؤمنون','النور','الفرقان','الشعراء','النمل','القصص','العنكبوت','الروم','لقمان','السجدة','الأحزاب','سبأ','فاطر','يس','الصافات','ص','الزمر','غافر','فصلت','الشورى','الزخرف','الدخان','الجاثية','الأحقاف','محمد','الفتح','الحجرات','ق','الذاريات','الطور','النجم','القمر','الرحمن','الواقعة','الحديد','المجادلة','الحشر','الممتحنة','الصف','الجمعة','المنافقون','التغابن','الطلاق','التحريم','الملك','القلم','الحاقة','المعارج','نوح','الجن','المزمل','المدثر','القيامة','الإنسان','المرسلات','النبأ','النازعات','عبس','التكوير','الانفطار','المطففين','الانشقاق','البروج','الطارق','الأعلى','الغاشية','الفجر','البلد','الشمس','الليل','الضحى','الشرح','التين','العلق','القدر','البينة','الزلزلة','العاديات','القارعة','التكاثر','العصر','الهمزة','الفيل','قريش','الماعون','الكوثر','الكافرون','النصر','المسد','الإخلاص','الفلق','الناس'];
  static const _surahAyahs = [7,286,200,176,120,165,206,75,129,109,123,111,43,52,99,128,111,110,98,135,112,78,118,64,77,227,93,88,69,60,34,30,73,54,45,83,182,88,75,85,54,53,89,59,37,35,38,29,18,45,60,49,62,55,78,96,29,22,24,13,14,11,11,18,12,12,30,52,52,44,28,28,20,56,40,31,50,40,46,42,29,19,36,25,22,17,19,26,30,20,15,21,11,8,8,19,5,8,8,11,11,8,3,9,5,4,7,3,6,3,5,4,5,6];
  static const _meccanSurahs = {1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,26,27,28,29,30,31,32,33,34,35,36,37,38,39,40,41,42,43,44,45,46,47,48,49,50,51,52,53,54,55,56,57,58,59,60,61,62,63,64,65,66,67,68,69,70,71,72,73,74,75,76,77,78,79,80,81,82,83,84,85,86};

  Future<void> _loadSurahs() async {
    setState(() {
      _surahs = List.generate(114, (i) => {
        'number': i + 1,
        'name': _surahNames[i],
        'numberOfAyahs': _surahAyahs[i],
        'revelationType': _meccanSurahs.contains(i + 1) ? 'Meccan' : 'Medinan',
      });
      _filteredSurahs = _surahs;
      _isLoading = false;
    });
  }

  void _filterSurahs(String query) {
    setState(() {
      if (query.isEmpty) { _filteredSurahs = _surahs; } else {
        _filteredSurahs = _surahs.where((s) {
          final name = (s['name'] ?? '').toString().toLowerCase();
          return name.contains(query.toLowerCase()) || s['number'].toString() == query;
        }).toList();
      }
    });
  }

  List<Map<String, dynamic>> get _favoriteSurahs {
    final favs = StorageService.favoriteSurahs;
    return _surahs.where((s) => favs.contains(s['number'].toString())).toList();
  }

  @override
  Widget build(BuildContext context) {
    final lastRead = StorageService.lastReadSurah;
    final lastSurahName = lastRead > 0 && lastRead <= 114 && _surahs.isNotEmpty
        ? _surahs.firstWhere((s) => s['number'] == lastRead, orElse: () => {'name': 'الفاتحة'})['name']
        : 'الفاتحة';

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('القرآن الكريم'),
        centerTitle: true,
        leading: IconButton(icon: const Icon(Icons.arrow_back_rounded), onPressed: () => Navigator.pop(context)),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppColors.primary,
          labelColor: AppColors.primary,
          unselectedLabelColor: AppColors.textMuted,
          dividerHeight: 0,
          tabs: const [Tab(text: 'السور'), Tab(text: 'المفضلة'), Tab(text: 'آخر قراءة')],
        ),
      ),
      body: Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: TextField(
            controller: _searchController, onChanged: _filterSurahs, textDirection: TextDirection.rtl,
            decoration: InputDecoration(
              hintText: 'ابحث عن سورة...', prefixIcon: const Icon(Icons.search_rounded, color: AppColors.textMuted),
              suffixIcon: _searchController.text.isNotEmpty ? IconButton(icon: const Icon(Icons.close_rounded, size: 20), onPressed: () { _searchController.clear(); _filterSurahs(''); }) : null,
            ),
          ),
        ),
        if (lastRead > 0) Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
          child: GestureDetector(
            onTap: () async {
              if (context.mounted) {
                await Navigator.pushNamed(context, AppRoutes.surahReader, arguments: {'surahNumber': lastRead, 'surahName': lastSurahName});
                if (context.mounted) setState(() {});
              }
            },
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: [AppColors.primary.withValues(alpha: 0.15), AppColors.primary.withValues(alpha: 0.05)]),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.primary.withValues(alpha: 0.2)),
              ),
              child: Row(children: [
                Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: AppColors.primary.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(12)), child: const Icon(Icons.bookmark_rounded, color: AppColors.primary, size: 20)),
                const SizedBox(width: 12),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Text('متابعة القراءة', style: TextStyle(fontSize: 12, color: AppColors.textMuted)),
                  Text('سورة ${lastSurahName.replaceAll('سُورَةُ ', '').replaceAll('سورة ', '')}', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.primary)),
                ])),
                const Icon(Icons.play_circle_rounded, color: AppColors.primary, size: 28),
              ]),
            ),
          ).animate().fadeIn(duration: 400.ms),
        ),
        Expanded(
          child: TabBarView(controller: _tabController, children: [
            _isLoading ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16), physics: const BouncingScrollPhysics(),
                  itemCount: _filteredSurahs.length,
                  itemBuilder: (context, index) => _buildSurahTile(_filteredSurahs[index], index),
                ),
            _favoriteSurahs.isEmpty
              ? Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                  Icon(Icons.favorite_border_rounded, size: 64, color: AppColors.textMuted.withValues(alpha: 0.3)),
                  const SizedBox(height: 16),
                  const Text('لا توجد سور مفضلة بعد', style: TextStyle(color: AppColors.textMuted)),
                  const SizedBox(height: 8),
                  const Text('اسحب على أي سورة لإضافتها', style: TextStyle(color: AppColors.textMuted, fontSize: 12)),
                ]))
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16), physics: const BouncingScrollPhysics(),
                  itemCount: _favoriteSurahs.length,
                  itemBuilder: (context, index) => _buildSurahTile(_favoriteSurahs[index], index),
                ),
            Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(color: AppColors.primary.withValues(alpha: 0.1), shape: BoxShape.circle),
                child: const Icon(Icons.menu_book_rounded, size: 48, color: AppColors.primary),
              ),
              const SizedBox(height: 24),
              Text('آخر قراءة: سورة $lastSurahName', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              Text('آية ${StorageService.lastReadAyah}', style: const TextStyle(color: AppColors.textMuted)),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: () async {
                  if (context.mounted) {
                    await Navigator.pushNamed(context, AppRoutes.surahReader, arguments: {'surahNumber': lastRead, 'surahName': lastSurahName});
                    if (context.mounted) setState(() {});
                  }
                },
                icon: const Icon(Icons.play_arrow_rounded), label: const Text('متابعة القراءة'),
              ),
            ])),
          ]),
        ),
      ]),
    );
  }

  Widget _buildSurahTile(Map<String, dynamic> surah, int index) {
    final number = surah['number'];
    final name = surah['name'] ?? 'سورة $number';
    final ayahCount = surah['numberOfAyahs'] ?? 0;
    final isMeccan = surah['revelationType'] == 'Meccan';
    final isFav = StorageService.isSurahFavorite(number.toString());

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      child: Dismissible(
        key: ValueKey('surah_$number'),
        direction: DismissDirection.startToEnd,
        confirmDismiss: (_) async {
          await StorageService.toggleFavoriteSurah(number.toString());
          setState(() {});
          return false;
        },
        background: Container(
          alignment: Alignment.centerLeft,
          padding: const EdgeInsets.only(left: 20),
          decoration: BoxDecoration(color: AppColors.accent.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(16)),
          child: Icon(isFav ? Icons.favorite : Icons.favorite_border, color: AppColors.accent),
        ),
        child: ListTile(
          onTap: () async {
            await StorageService.setLastReadSurah(number);
            if (context.mounted) {
              await Navigator.pushNamed(context, AppRoutes.surahReader, arguments: {'surahNumber': number, 'surahName': name});
              if (context.mounted) setState(() {});
            }
          },
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          tileColor: Theme.of(context).cardColor,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          leading: Container(
            width: 44, height: 44,
            decoration: BoxDecoration(color: AppColors.primary.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(12)),
            child: Center(child: Text('$number', style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w700, fontSize: 16))),
          ),
          title: Text('سورة $name', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 18)),
          subtitle: Text('${isMeccan ? 'مكية' : 'مدنية'} - $ayahCount آية', style: const TextStyle(fontSize: 13, color: AppColors.textMuted)),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                icon: Icon(isFav ? Icons.favorite_rounded : Icons.favorite_border_rounded, size: 22, color: isFav ? AppColors.accent : AppColors.textMuted),
                onPressed: () async {
                  await StorageService.toggleFavoriteSurah(number.toString());
                  setState(() {});
                },
              ),
              const Icon(Icons.chevron_left_rounded, color: AppColors.textMuted),
            ]
          ),
        ),
      ),
    ).animate().fadeIn(delay: Duration(milliseconds: index.clamp(0, 20) * 30), duration: 300.ms);
  }
}
