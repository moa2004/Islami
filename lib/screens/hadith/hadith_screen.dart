import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:share_plus/share_plus.dart';
import 'package:http/http.dart' as http;
import '../../app/theme.dart';
class HadithScreen extends StatefulWidget {
  const HadithScreen({super.key});
  @override
  State<HadithScreen> createState() => _HadithScreenState();
}
class _HadithScreenState extends State<HadithScreen> {
  int _selectedCategory = 0;
  bool _isLoading = true;
  final Map<String, List<Map<String, String>>> _hadithData = {};
  final List<String> _categoryKeys = ['nawawi', 'bukhari', 'muslim', 'abudawud', 'tirmidhi', 'ibnmajah'];
  final List<String> _categoryNames = ['الأربعون النووية', 'صحيح البخاري', 'صحيح مسلم', 'سنن أبي داود', 'جامع الترمذي', 'سنن ابن ماجه'];
  final Map<String, String> _apiKeys = {
    'bukhari': 'ara-bukhari',
    'muslim': 'ara-muslim1',
    'abudawud': 'ara-abudawud',
    'tirmidhi': 'ara-tirmidhi',
    'nasai': 'ara-nasai',
    'ibnmajah': 'ara-ibnmajah',
    'malik': 'ara-malik',
    'nawawi': 'ara-nawawi',
  };
  @override
  void initState() {
    super.initState();
    _loadHadiths();
  }
  Future<void> _loadHadiths() async {
    setState(() => _isLoading = true);
    final key = _categoryKeys[_selectedCategory];
    if (_hadithData.containsKey(key)) {
      setState(() => _isLoading = false);
      return;
    }
    try {
      final edition = _apiKeys[key];
      final url = 'https://cdn.jsdelivr.net/gh/fawazahmed0/hadith-api@1/editions/$edition.json';
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        final data = json.decode(utf8.decode(response.bodyBytes));
        final List<dynamic> hadiths = data['hadiths'];
        
        final List<Map<String, String>> formattedList = hadiths
            .where((h) => h['text'] != null && h['text'].toString().trim().isNotEmpty)
            .map((h) => {
                  'number': h['hadithnumber'].toString(),
                  'title': 'حديث رقم ${h['hadithnumber']}',
                  'text': h['text'].toString().replaceAll('صلى الله عليه وسلم', 'ﷺ'),
                }).toList();

        setState(() {
          _hadithData[key] = formattedList;
          _isLoading = false;
        });
      } else {
        throw Exception('Failed to load');
      }
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(title: const Text('الحديث الشريف'), centerTitle: true),
        body: const Center(child: CircularProgressIndicator(color: AppColors.primary)),
      );
    }

    final currentKey = _categoryKeys[_selectedCategory];
    final currentList = _hadithData[currentKey] ?? [];

    return Scaffold(
      appBar: AppBar(
        title: const Text('الحديث الشريف'),
        centerTitle: true,
      ),
      body: Column(
        children: [
          _buildCategories(),
          Expanded(
            child: ListView.builder(
              key: ValueKey(currentKey),
              padding: const EdgeInsets.all(16),
              itemCount: currentList.length,
              itemBuilder: (context, index) => _buildHadithCard(currentList[index], index),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategories() {
    return Container(
      height: 60,
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: _categoryNames.length,
        itemBuilder: (context, index) {
          final isSelected = _selectedCategory == index;
          return GestureDetector(
            onTap: () {
              if (_selectedCategory != index) {
                setState(() {
                  _selectedCategory = index;
                });
                _loadHadiths();
              }
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              margin: const EdgeInsets.only(left: 12),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              decoration: BoxDecoration(
                color: isSelected ? AppColors.primary : Theme.of(context).cardColor,
                borderRadius: BorderRadius.circular(30),
                border: Border.all(color: isSelected ? AppColors.primary : Theme.of(context).dividerColor),
                boxShadow: isSelected
                    ? [BoxShadow(color: AppColors.primary.withValues(alpha: 0.3), blurRadius: 8, offset: const Offset(0, 4))]
                    : [],
              ),
              child: Center(
                child: Text(
                  _categoryNames[index],
                  style: TextStyle(color: isSelected ? Colors.white : AppColors.textMuted, fontWeight: FontWeight.bold, fontSize: 14),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildHadithCard(Map<String, String> hadith, int index) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Theme.of(context).dividerColor),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.1),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
            ),
            child: Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle),
                  child: Center(
                    child: Text(hadith['number']!, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(hadith['title']!, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.primary)),
                ),
                IconButton(
                  icon: const Icon(Icons.share_rounded, color: AppColors.primary),
                  onPressed: () {
                    Share.share('${hadith['title']}\n\n${hadith['text']}\n\nتطبيق المسلم');
                  },
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                Text(
                  hadith['text']!,
                  style: const TextStyle(fontSize: 18, height: 1.8, fontWeight: FontWeight.w600, fontFamily: 'Amiri'),
                  textAlign: TextAlign.justify,
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    if (hadith['narrator'] != null && hadith['narrator']!.isNotEmpty)
                      Expanded(
                        child: Text(hadith['narrator']!, style: const TextStyle(fontSize: 14, color: AppColors.textMuted)),
                      )
                    else
                      const Spacer(),
                    if (hadith['source'] != null && hadith['source']!.isNotEmpty)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                        decoration: BoxDecoration(color: Theme.of(context).scaffoldBackgroundColor, borderRadius: BorderRadius.circular(12)),
                        child: Text(hadith['source']!, style: const TextStyle(fontSize: 12, color: AppColors.textMuted)),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    ).animate().fadeIn(delay: Duration(milliseconds: index * 50)).slideY(begin: 0.1);
  }
}
