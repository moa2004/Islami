import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../app/theme.dart';

class QuizScreen extends StatefulWidget {
  const QuizScreen({super.key});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  List<dynamic> _categories = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadQuizzes();
  }

  Future<void> _loadQuizzes() async {
    try {
      final String response = await rootBundle.loadString('assets/json/quiz.json');
      final data = await json.decode(response);
      setState(() {
        _categories = data['categories'] ?? [];
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('اختبر معلوماتك'), centerTitle: true),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
          : ListView.builder(
              padding: const EdgeInsets.all(20),
              itemCount: _categories.length,
              itemBuilder: (context, index) {
                final category = _categories[index];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => QuizGameScreen(category: category),
                        ),
                      );
                    },
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            AppColors.primary.withValues(alpha: 0.1),
                            AppColors.secondary.withValues(alpha: 0.05),
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: theme.dividerColor),
                      ),
                      padding: const EdgeInsets.all(20),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: AppColors.primary.withValues(alpha: 0.2),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.quiz_rounded, color: AppColors.primary, size: 28),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  category['name'] ?? '',
                                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${(category['questions'] as List).length} أسئلة',
                                  style: const TextStyle(color: AppColors.textMuted),
                                ),
                              ],
                            ),
                          ),
                          const Icon(Icons.chevron_left_rounded, color: AppColors.textMuted),
                        ],
                      ),
                    ).animate().fadeIn(delay: Duration(milliseconds: index * 50)).slideX(),
                  ),
                );
              },
            ),
    );
  }
}

class QuizGameScreen extends StatefulWidget {
  final Map<String, dynamic> category;
  const QuizGameScreen({super.key, required this.category});

  @override
  State<QuizGameScreen> createState() => _QuizGameScreenState();
}

class _QuizGameScreenState extends State<QuizGameScreen> {
  late List<dynamic> _questions;
  int _currentIndex = 0;
  int _score = 0;
  int? _selectedAnswer;
  bool _isAnswered = false;

  @override
  void initState() {
    super.initState();
    _questions = widget.category['questions'] ?? [];
    _questions.shuffle();
  }

  void _submitAnswer(int index) {
    if (_isAnswered) return;
    setState(() {
      _selectedAnswer = index;
      _isAnswered = true;
      if (index == _questions[_currentIndex]['answer']) {
        _score++;
      }
    });

    Future.delayed(const Duration(milliseconds: 1500), () {
      if (!mounted) return;
      if (_currentIndex < _questions.length - 1) {
        setState(() {
          _currentIndex++;
          _selectedAnswer = null;
          _isAnswered = false;
        });
      } else {
        _showResult();
      }
    });
  }

  void _showResult() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('النتيجة', textAlign: TextAlign.center),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.emoji_events_rounded, color: AppColors.gold, size: 64),
            const SizedBox(height: 16),
            Text(
              'لقد أجبت بشكل صحيح على\n$_score من ${_questions.length}',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ],
        ),
        actions: [
          Center(
            child: ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                Navigator.pop(context);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: const Text('العودة للقسم'),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_questions.isEmpty) return Scaffold(appBar: AppBar(), body: const Center(child: Text('لا توجد أسئلة')));
    
    final question = _questions[_currentIndex];
    final options = question['options'] as List<dynamic>;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text('${_currentIndex + 1} / ${_questions.length}'),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: theme.cardColor,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: theme.dividerColor),
                boxShadow: [
                  BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, 4)),
                ],
              ),
              child: Text(
                question['q'] ?? '',
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, height: 1.5),
                textAlign: TextAlign.center,
              ),
            ).animate().scale(),
            const SizedBox(height: 32),
            ...List.generate(options.length, (index) {
              Color getButtonColor() {
                if (!_isAnswered) return theme.cardColor;
                if (index == question['answer']) return Colors.green.withValues(alpha: 0.2);
                if (index == _selectedAnswer) return Colors.red.withValues(alpha: 0.2);
                return theme.cardColor;
              }

              Color getBorderColor() {
                if (!_isAnswered) return theme.dividerColor;
                if (index == question['answer']) return Colors.green;
                if (index == _selectedAnswer) return Colors.red;
                return theme.dividerColor;
              }

              return Padding(
                padding: const EdgeInsets.only(bottom: 16.0),
                child: GestureDetector(
                  onTap: () => _submitAnswer(index),
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: getButtonColor(),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: getBorderColor(), width: _isAnswered && (index == question['answer'] || index == _selectedAnswer) ? 2 : 1),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            options[index].toString(),
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: _selectedAnswer == index ? FontWeight.bold : FontWeight.normal,
                            ),
                          ),
                        ),
                        if (_isAnswered && index == question['answer'])
                          const Icon(Icons.check_circle_rounded, color: Colors.green)
                        else if (_isAnswered && index == _selectedAnswer)
                          const Icon(Icons.cancel_rounded, color: Colors.red),
                      ],
                    ),
                  ),
                ).animate().fadeIn(delay: Duration(milliseconds: index * 100)),
              );
            }),
          ],
        ),
      ),
    );
  }
}
