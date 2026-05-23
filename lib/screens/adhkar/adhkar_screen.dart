import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../app/theme.dart';

class AdhkarScreen extends StatefulWidget {
  const AdhkarScreen({super.key});

  @override
  State<AdhkarScreen> createState() => _AdhkarScreenState();
}

class _AdhkarScreenState extends State<AdhkarScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  Map<String, List<Map<String, dynamic>>> _adhkarData = {};
  bool _isLoading = true;

  final Map<String, String> _categoryNames = {
    'morning': 'أذكار الصباح',
    'evening': 'أذكار المساء',
    'sleep': 'أذكار النوم',
    'prayer': 'أذكار الصلاة',
    'mosque': 'أذكار المسجد',
    'home': 'أذكار المنزل',
    'food': 'أذكار الطعام',
    'travel': 'أذكار السفر',
    'adhaan': 'أذكار الأذان',
    'wudu': 'أذكار الوضوء',
    'distress': 'أدعية الكرب',
    'sickness': 'أدعية المرض',
    'rain': 'أذكار المطر',
    'general': 'أذكار عامة',
  };

  @override
  void initState() {
    super.initState();
    _loadAdhkar();
  }

  Future<void> _loadAdhkar() async {
    try {
      final String response = await rootBundle.loadString('assets/json/adhkar.json');
      final Map<String, dynamic> data = json.decode(response);

      final Map<String, List<Map<String, dynamic>>> formattedData = {};
      data.forEach((key, value) {
        if (value is List) {
          formattedData[key] = value.map((e) {
            return {
              'id': e['id'],
              'title': e['title'],
              'text': e['text'],
              'count': e['count'],
              'max_count': e['count'],
              'source': e['source'],
            };
          }).toList();
        }
      });

      setState(() {
        _adhkarData = formattedData;
        _isLoading = false;
        _tabController = TabController(length: _adhkarData.keys.length, vsync: this);
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    if (!_isLoading) _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(title: const Text('الأذكار'), centerTitle: true),
        body: const Center(child: CircularProgressIndicator(color: AppColors.primary)),
      );
    }

    if (_adhkarData.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('الأذكار'), centerTitle: true),
        body: const Center(child: Text('لا توجد أذكار', style: TextStyle(color: AppColors.textMuted))),
      );
    }

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('الأذكار'),
          centerTitle: true,
          bottom: TabBar(
            controller: _tabController,
            indicatorColor: AppColors.primary,
            labelColor: AppColors.primary,
            unselectedLabelColor: AppColors.textMuted,
            isScrollable: true,
            tabs: _adhkarData.keys.map((key) => Tab(text: _categoryNames[key] ?? key)).toList(),
          ),
        ),
        body: TabBarView(
          controller: _tabController,
          children: _adhkarData.keys.map((category) {
            final list = _adhkarData[category]!;
            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: list.length,
              itemBuilder: (context, index) {
                final dhikr = list[index];
                final isDone = (dhikr['count'] as int) <= 0;

                return GestureDetector(
                  onTap: () {
                    if ((dhikr['count'] as int) > 0) {
                      HapticFeedback.lightImpact();
                      setState(() {
                        dhikr['count'] = (dhikr['count'] as int) - 1;
                      });
                    }
                  },
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: isDone ? Theme.of(context).cardColor.withValues(alpha: 0.5) : Theme.of(context).cardColor,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: isDone ? Colors.green.withValues(alpha: 0.5) : Theme.of(context).dividerColor),
                    ),
                    child: Stack(
                      children: [
                        if (isDone)
                          Positioned.fill(
                            child: Align(
                              alignment: Alignment.center,
                              child: Icon(Icons.check_circle_rounded, size: 80, color: Colors.green.withValues(alpha: 0.1)),
                            ),
                          ),
                        Column(
                          children: [
                            if (dhikr['title'] != null && dhikr['title'].toString().isNotEmpty)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 12),
                                child: Text(
                                  dhikr['title'],
                                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.primary),
                                  textAlign: TextAlign.center,
                                  textDirection: TextDirection.rtl,
                                ),
                              ),
                            Text(
                              dhikr['text'],
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                                height: 1.8,
                                color: isDone ? AppColors.textMuted : null,
                              ),
                              textAlign: TextAlign.center,
                              textDirection: TextDirection.rtl,
                            ),
                            const SizedBox(height: 16),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    dhikr['source'] ?? '',
                                    style: TextStyle(fontSize: 12, color: isDone ? AppColors.textMuted.withValues(alpha: 0.5) : AppColors.textMuted),
                                    textDirection: TextDirection.rtl,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                GestureDetector(
                                  onTap: () {
                                    setState(() {
                                      dhikr['count'] = dhikr['max_count'];
                                    });
                                  },
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                                    decoration: BoxDecoration(
                                      color: isDone ? Colors.green.withValues(alpha: 0.2) : AppColors.primary.withValues(alpha: 0.15),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        if (isDone)
                                          const Padding(
                                            padding: EdgeInsets.only(left: 4),
                                            child: Icon(Icons.check_rounded, size: 16, color: Colors.green),
                                          ),
                                        Text(
                                          isDone ? 'اكتمل' : '${dhikr['count']}',
                                          style: TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.bold,
                                            color: isDone ? Colors.green : AppColors.primary,
                                          ),
                                        ),
                                        if (!isDone)
                                          Padding(
                                            padding: const EdgeInsets.only(right: 4),
                                            child: Icon(Icons.touch_app_rounded, size: 14, color: AppColors.primary.withValues(alpha: 0.5)),
                                          ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  ).animate().fadeIn(delay: Duration(milliseconds: index * 20)).scale(begin: const Offset(0.98, 0.98)),
                );
              },
            );
          }).toList(),
        ),
      ),
    );
  }
}
