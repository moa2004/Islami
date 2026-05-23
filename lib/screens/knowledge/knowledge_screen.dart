import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../app/routes.dart';

class KnowledgeScreen extends StatelessWidget {
  const KnowledgeScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final categories = [
      _KC('العقيدة الإسلامية', 'أصول الإيمان والتوحيد وأنواعه', Icons.star_rounded, const Color(0xFFF59E0B), 'aqeedah', 6),
      _KC('أركان الإسلام', 'الشهادتان والصلاة والزكاة والصيام والحج', Icons.check_circle_rounded, const Color(0xFF10B981), 'pillars_islam', 5),
      _KC('أركان الإيمان', 'الإيمان بالله وملائكته وكتبه ورسله واليوم الآخر والقدر', Icons.auto_awesome_rounded, const Color(0xFF6366F1), 'pillars_iman', 6),
      _KC('السيرة النبوية', 'حياة النبي محمد ﷺ من الميلاد إلى الوفاة', Icons.menu_book_rounded, const Color(0xFF8B5CF6), 'seerah', 6),
      _KC('قصص الأنبياء', 'قصص الأنبياء والرسل عليهم السلام', Icons.auto_stories_rounded, const Color(0xFF06B6D4), 'prophets', 5),
      _KC('الفقه الإسلامي', 'أحكام الطهارة والصلاة والمعاملات', Icons.school_rounded, const Color(0xFFEC4899), 'fiqh', 8),
      _KC('الكبائر', 'التحذير من كبائر الذنوب والمعاصي', Icons.warning_rounded, const Color(0xFFEF4444), 'kabair', 7),
      _KC('المذاهب الأربعة', 'التعريف بالمذاهب الفقهية والأئمة', Icons.account_balance_rounded, const Color(0xFF14B8A6), 'madhabs', 4),
      _KC('علامات الساعة', 'علامات يوم القيامة الصغرى والكبرى', Icons.access_time_rounded, const Color(0xFFF97316), 'signs', 6),
      _KC('آداب إسلامية', 'آداب الطعام والسلام والمجلس والدعاء', Icons.handshake_rounded, const Color(0xFF22C55E), 'adab', 6),
      _KC('تزكية النفس', 'علاج أمراض القلوب والتقرب إلى الله', Icons.favorite_rounded, const Color(0xFFE11D48), 'tazkiya', 6),
      _KC('القراءات العشر', 'القراءات القرآنية وأنواعها وأسانيدها', Icons.record_voice_over_rounded, const Color(0xFF7C3AED), 'qiraat', 10),
    ];
    return Scaffold(
      appBar: AppBar(title: const Text('العلم الشرعي'), centerTitle: true, leading: IconButton(icon: const Icon(Icons.arrow_back_rounded), onPressed: () => Navigator.pop(context))),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        physics: const BouncingScrollPhysics(),
        itemCount: categories.length,
        itemBuilder: (context, index) {
          final cat = categories[index];
          return Container(
            margin: const EdgeInsets.only(bottom: 10),
            child: ListTile(
              onTap: () => Navigator.pushNamed(context, AppRoutes.knowledgeDetail, arguments: {'category': cat.key, 'title': cat.title}),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
              tileColor: theme.colorScheme.surface,
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              leading: Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: cat.color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(14)), child: Icon(cat.icon, color: cat.color, size: 24)),
              title: Text(cat.title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
              subtitle: Padding(padding: const EdgeInsets.only(top: 4), child: Text('${cat.desc} (${cat.count} درس)', style: TextStyle(fontSize: 12, color: theme.hintColor), maxLines: 2, overflow: TextOverflow.ellipsis)),
              trailing: Icon(Icons.chevron_left_rounded, color: theme.hintColor),
            ),
          ).animate().fadeIn(delay: Duration(milliseconds: index * 40), duration: 400.ms).slideX(begin: 0.05, end: 0);
        },
      ),
    );
  }
}
class _KC {
  final String title, desc, key;
  final IconData icon;
  final Color color;
  final int count;
  _KC(this.title, this.desc, this.icon, this.color, this.key, this.count);
}
