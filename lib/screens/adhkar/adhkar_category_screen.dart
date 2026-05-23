import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import '../../app/theme.dart';

class AdhkarCategoryScreen extends StatefulWidget {
  final String category;
  final String title;

  const AdhkarCategoryScreen({
    super.key,
    required this.category,
    required this.title,
  });

  @override
  State<AdhkarCategoryScreen> createState() => _AdhkarCategoryScreenState();
}

class _AdhkarCategoryScreenState extends State<AdhkarCategoryScreen> {
  late List<Map<String, dynamic>> _adhkar;

  @override
  void initState() {
    super.initState();
    _adhkar = _getAdhkar(widget.category);
  }

  List<Map<String, dynamic>> _getAdhkar(String category) {
    switch (category) {
      case 'morning':
        return [
          {'text': 'أَصْبَحْنَا وَأَصْبَحَ الْمُلْكُ لِلَّهِ، وَالْحَمْدُ لِلَّهِ، لَا إِلَهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ وَهُوَ عَلَى كُلِّ شَيْءٍ قَدِيرٌ', 'count': 1, 'source': 'رواه أبو داود'},
          {'text': 'اللَّهُمَّ بِكَ أَصْبَحْنَا، وَبِكَ أَمْسَيْنَا، وَبِكَ نَحْيَا، وَبِكَ نَمُوتُ، وَإِلَيْكَ النُّشُورُ', 'count': 1, 'source': 'رواه الترمذي'},
          {'text': 'اللَّهُمَّ أَنْتَ رَبِّي لَا إِلَهَ إِلَّا أَنْتَ، خَلَقْتَنِي وَأَنَا عَبْدُكَ، وَأَنَا عَلَى عَهْدِكَ وَوَعْدِكَ مَا اسْتَطَعْتُ، أَعُوذُ بِكَ مِنْ شَرِّ مَا صَنَعْتُ، أَبُوءُ لَكَ بِنِعْمَتِكَ عَلَيَّ، وَأَبُوءُ بِذَنْبِي فَاغْفِرْ لِي فَإِنَّهُ لَا يَغْفِرُ الذُّنُوبَ إِلَّا أَنْتَ', 'count': 1, 'source': 'سيد الاستغفار - رواه البخاري'},
          {'text': 'سُبْحَانَ اللَّهِ وَبِحَمْدِهِ', 'count': 100, 'source': 'رواه مسلم'},
          {'text': 'لَا إِلَهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ، وَهُوَ عَلَى كُلِّ شَيْءٍ قَدِيرٌ', 'count': 10, 'source': 'رواه البخاري ومسلم'},
          {'text': 'اللَّهُمَّ إِنِّي أَسْأَلُكَ الْعَافِيَةَ فِي الدُّنْيَا وَالْآخِرَةِ، اللَّهُمَّ إِنِّي أَسْأَلُكَ الْعَفْوَ وَالْعَافِيَةَ فِي دِينِي وَدُنْيَايَ وَأَهْلِي وَمَالِي', 'count': 1, 'source': 'رواه أبو داود وابن ماجه'},
          {'text': 'بِسْمِ اللَّهِ الَّذِي لَا يَضُرُّ مَعَ اسْمِهِ شَيْءٌ فِي الْأَرْضِ وَلَا فِي السَّمَاءِ وَهُوَ السَّمِيعُ الْعَلِيمُ', 'count': 3, 'source': 'رواه أبو داود والترمذي'},
          {'text': 'رَضِيتُ بِاللَّهِ رَبًّا، وَبِالْإِسْلَامِ دِينًا، وَبِمُحَمَّدٍ ﷺ نَبِيًّا', 'count': 3, 'source': 'رواه أبو داود والترمذي'},
          {'text': 'يَا حَيُّ يَا قَيُّومُ بِرَحْمَتِكَ أَسْتَغِيثُ، أَصْلِحْ لِي شَأْنِي كُلَّهُ، وَلَا تَكِلْنِي إِلَى نَفْسِي طَرْفَةَ عَيْنٍ', 'count': 1, 'source': 'رواه الحاكم'},
          {'text': 'حَسْبِيَ اللَّهُ لَا إِلَهَ إِلَّا هُوَ، عَلَيْهِ تَوَكَّلْتُ وَهُوَ رَبُّ الْعَرْشِ الْعَظِيمِ', 'count': 7, 'source': 'رواه أبو داود'},
          {'text': 'أَسْتَغْفِرُ اللَّهَ وَأَتُوبُ إِلَيْهِ', 'count': 100, 'source': 'رواه البخاري ومسلم'},
          {'text': 'أَعُوذُ بِاللَّهِ السَّمِيعِ الْعَلِيمِ مِنَ الشَّيْطَانِ الرَّجِيمِ', 'count': 3, 'source': 'رواه أبو داود'},
          {'text': 'اللَّهُمَّ إِنِّي أَعُوذُ بِكَ مِنَ الْهَمِّ وَالْحَزَنِ، وَأَعُوذُ بِكَ مِنَ الْعَجْزِ وَالْكَسَلِ، وَأَعُوذُ بِكَ مِنَ الْجُبْنِ وَالْبُخْلِ، وَأَعُوذُ بِكَ مِنْ غَلَبَةِ الدَّيْنِ وَقَهْرِ الرِّجَالِ', 'count': 1, 'source': 'رواه أبو داود'},
          {'text': 'اللَّهُمَّ عَافِنِي فِي بَدَنِي، اللَّهُمَّ عَافِنِي فِي سَمْعِي، اللَّهُمَّ عَافِنِي فِي بَصَرِي، لَا إِلَهَ إِلَّا أَنْتَ', 'count': 3, 'source': 'رواه أبو داود'},
          {'text': 'اللَّهُمَّ إِنِّي أَسْأَلُكَ عِلْمًا نَافِعًا، وَرِزْقًا طَيِّبًا، وَعَمَلًا مُتَقَبَّلًا', 'count': 1, 'source': 'رواه ابن ماجه'},
        ];
      case 'evening':
        return [
          {'text': 'أَمْسَيْنَا وَأَمْسَى الْمُلْكُ لِلَّهِ، وَالْحَمْدُ لِلَّهِ، لَا إِلَهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ وَهُوَ عَلَى كُلِّ شَيْءٍ قَدِيرٌ', 'count': 1, 'source': 'رواه أبو داود'},
          {'text': 'اللَّهُمَّ بِكَ أَمْسَيْنَا، وَبِكَ أَصْبَحْنَا، وَبِكَ نَحْيَا، وَبِكَ نَمُوتُ، وَإِلَيْكَ الْمَصِيرُ', 'count': 1, 'source': 'رواه الترمذي'},
          {'text': 'اللَّهُمَّ أَنْتَ رَبِّي لَا إِلَهَ إِلَّا أَنْتَ، خَلَقْتَنِي وَأَنَا عَبْدُكَ، وَأَنَا عَلَى عَهْدِكَ وَوَعْدِكَ مَا اسْتَطَعْتُ، أَعُوذُ بِكَ مِنْ شَرِّ مَا صَنَعْتُ، أَبُوءُ لَكَ بِنِعْمَتِكَ عَلَيَّ، وَأَبُوءُ بِذَنْبِي فَاغْفِرْ لِي فَإِنَّهُ لَا يَغْفِرُ الذُّنُوبَ إِلَّا أَنْتَ', 'count': 1, 'source': 'سيد الاستغفار - رواه البخاري'},
          {'text': 'سُبْحَانَ اللَّهِ وَبِحَمْدِهِ', 'count': 100, 'source': 'رواه مسلم'},
          {'text': 'أَعُوذُ بِكَلِمَاتِ اللَّهِ التَّامَّاتِ مِنْ شَرِّ مَا خَلَقَ', 'count': 3, 'source': 'رواه مسلم'},
          {'text': 'اللَّهُمَّ إِنِّي أَسْأَلُكَ الْعَافِيَةَ فِي الدُّنْيَا وَالْآخِرَةِ', 'count': 1, 'source': 'رواه أبو داود'},
          {'text': 'بِسْمِ اللَّهِ الَّذِي لَا يَضُرُّ مَعَ اسْمِهِ شَيْءٌ فِي الْأَرْضِ وَلَا فِي السَّمَاءِ وَهُوَ السَّمِيعُ الْعَلِيمُ', 'count': 3, 'source': 'رواه أبو داود والترمذي'},
          {'text': 'رَضِيتُ بِاللَّهِ رَبًّا، وَبِالْإِسْلَامِ دِينًا، وَبِمُحَمَّدٍ ﷺ نَبِيًّا', 'count': 3, 'source': 'رواه أبو داود'},
          {'text': 'اللَّهُمَّ عَالِمَ الْغَيْبِ وَالشَّهَادَةِ فَاطِرَ السَّمَاوَاتِ وَالْأَرْضِ، رَبَّ كُلِّ شَيْءٍ وَمَلِيكَهُ، أَشْهَدُ أَنْ لَا إِلَهَ إِلَّا أَنْتَ، أَعُوذُ بِكَ مِنْ شَرِّ نَفْسِي وَمِنْ شَرِّ الشَّيْطَانِ وَشِرْكِهِ', 'count': 1, 'source': 'رواه الترمذي'},
          {'text': 'اللَّهُمَّ إِنِّي أَعُوذُ بِكَ مِنَ الْهَمِّ وَالْحَزَنِ، وَأَعُوذُ بِكَ مِنَ الْعَجْزِ وَالْكَسَلِ، وَأَعُوذُ بِكَ مِنَ الْجُبْنِ وَالْبُخْلِ، وَأَعُوذُ بِكَ مِنْ غَلَبَةِ الدَّيْنِ وَقَهْرِ الرِّجَالِ', 'count': 1, 'source': 'رواه أبو داود'},
          {'text': 'حَسْبِيَ اللَّهُ لَا إِلَهَ إِلَّا هُوَ، عَلَيْهِ تَوَكَّلْتُ وَهُوَ رَبُّ الْعَرْشِ الْعَظِيمِ', 'count': 7, 'source': 'رواه أبو داود'},
          {'text': 'أَسْتَغْفِرُ اللَّهَ وَأَتُوبُ إِلَيْهِ', 'count': 100, 'source': 'رواه البخاري ومسلم'},
        ];
      case 'sleep':
        return [
          {'text': 'بِاسْمِكَ اللَّهُمَّ أَمُوتُ وَأَحْيَا', 'count': 1, 'source': 'رواه البخاري'},
          {'text': 'اللَّهُمَّ قِنِي عَذَابَكَ يَوْمَ تَبْعَثُ عِبَادَكَ', 'count': 3, 'source': 'رواه أبو داود والترمذي'},
          {'text': 'سُبْحَانَ اللَّهِ', 'count': 33, 'source': 'رواه البخاري ومسلم'},
          {'text': 'الْحَمْدُ لِلَّهِ', 'count': 33, 'source': 'رواه البخاري ومسلم'},
          {'text': 'اللَّهُ أَكْبَرُ', 'count': 34, 'source': 'رواه البخاري ومسلم'},
          {'text': 'اللَّهُمَّ أَسْلَمْتُ نَفْسِي إِلَيْكَ، وَفَوَّضْتُ أَمْرِي إِلَيْكَ، وَوَجَّهْتُ وَجْهِي إِلَيْكَ، وَأَلْجَأْتُ ظَهْرِي إِلَيْكَ، رَغْبَةً وَرَهْبَةً إِلَيْكَ', 'count': 1, 'source': 'رواه البخاري ومسلم'},
          {'text': 'اللَّهُمَّ بِاسْمِكَ أَحْيَا وَبِاسْمِكَ أَمُوتُ', 'count': 1, 'source': 'رواه البخاري'},
          {'text': 'الْحَمْدُ لِلَّهِ الَّذِي أَطْعَمَنَا وَسَقَانَا، وَكَفَانَا وَآوَانَا', 'count': 1, 'source': 'رواه مسلم'},
        ];
      case 'wakeup':
        return [
          {'text': 'الْحَمْدُ لِلَّهِ الَّذِي أَحْيَانَا بَعْدَ مَا أَمَاتَنَا وَإِلَيْهِ النُّشُورُ', 'count': 1, 'source': 'رواه البخاري'},
          {'text': 'لَا إِلَهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ، وَهُوَ عَلَى كُلِّ شَيْءٍ قَدِيرٌ', 'count': 1, 'source': 'رواه البخاري'},
          {'text': 'سُبْحَانَ اللَّهِ وَبِحَمْدِهِ، سُبْحَانَ اللَّهِ الْعَظِيمِ', 'count': 3, 'source': 'رواه البخاري'},
        ];
      case 'afterPrayer':
        return [
          {'text': 'أَسْتَغْفِرُ اللَّهَ (ثلاثاً) اللَّهُمَّ أَنْتَ السَّلَامُ وَمِنْكَ السَّلَامُ تَبَارَكْتَ يَا ذَا الْجَلَالِ وَالْإِكْرَامِ', 'count': 1, 'source': 'رواه مسلم'},
          {'text': 'سُبْحَانَ اللَّهِ', 'count': 33, 'source': 'رواه مسلم'},
          {'text': 'الْحَمْدُ لِلَّهِ', 'count': 33, 'source': 'رواه مسلم'},
          {'text': 'اللَّهُ أَكْبَرُ', 'count': 33, 'source': 'رواه مسلم'},
          {'text': 'لَا إِلَهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ وَهُوَ عَلَى كُلِّ شَيْءٍ قَدِيرٌ', 'count': 1, 'source': 'تمام المائة - رواه مسلم'},
          {'text': 'آية الكرسي: اللَّهُ لَا إِلَٰهَ إِلَّا هُوَ الْحَيُّ الْقَيُّومُ لَا تَأْخُذُهُ سِنَةٌ وَلَا نَوْمٌ لَهُ مَا فِي السَّمَاوَاتِ وَمَا فِي الْأَرْضِ مَنْ ذَا الَّذِي يَشْفَعُ عِنْدَهُ إِلَّا بِإِذْنِهِ', 'count': 1, 'source': 'النسائي'},
          {'text': 'لَا إِلَهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ، يُحْيِي وَيُمِيتُ وَهُوَ عَلَى كُلِّ شَيْءٍ قَدِيرٌ', 'count': 10, 'source': 'بعد المغرب والفجر - رواه الترمذي'},
          {'text': 'اللَّهُمَّ إِنِّي أَعُوذُ بِكَ مِنَ الْجُبْنِ، وَأَعُوذُ بِكَ مِنْ أَنْ أُرَدَّ إِلَى أَرْذَلِ الْعُمُرِ، وَأَعُوذُ بِكَ مِنْ فِتْنَةِ الدُّنْيَا، وَأَعُوذُ بِكَ مِنْ عَذَابِ الْقَبْرِ', 'count': 1, 'source': 'رواه البخاري'},
        ];
      case 'tasbih':
        return [
          {'text': 'سُبْحَانَ اللَّهِ', 'count': 33, 'source': ''},
          {'text': 'الْحَمْدُ لِلَّهِ', 'count': 33, 'source': ''},
          {'text': 'اللَّهُ أَكْبَرُ', 'count': 34, 'source': ''},
          {'text': 'لَا إِلَهَ إِلَّا اللَّهُ', 'count': 100, 'source': ''},
          {'text': 'سُبْحَانَ اللَّهِ وَبِحَمْدِهِ سُبْحَانَ اللَّهِ الْعَظِيمِ', 'count': 100, 'source': 'كلمتان حبيبتان إلى الرحمن - رواه البخاري'},
          {'text': 'لَا حَوْلَ وَلَا قُوَّةَ إِلَّا بِاللَّهِ', 'count': 100, 'source': 'كنز من كنوز الجنة'},
          {'text': 'أَسْتَغْفِرُ اللَّهَ وَأَتُوبُ إِلَيْهِ', 'count': 100, 'source': 'رواه البخاري'},
          {'text': 'سُبْحَانَ اللَّهِ وَبِحَمْدِهِ عَدَدَ خَلْقِهِ، وَرِضَا نَفْسِهِ، وَزِنَةَ عَرْشِهِ، وَمِدَادَ كَلِمَاتِهِ', 'count': 3, 'source': 'رواه مسلم'},
          {'text': 'اللَّهُمَّ صَلِّ وَسَلِّمْ عَلَى نَبِيِّنَا مُحَمَّدٍ', 'count': 10, 'source': 'رواه مسلم'},
        ];
      default:
        return [
          {'text': 'اللَّهُمَّ اغْفِرْ لِي وَارْحَمْنِي وَاهْدِنِي وَعَافِنِي وَارْزُقْنِي', 'count': 1, 'source': 'رواه مسلم'},
          {'text': 'رَبَّنَا آتِنَا فِي الدُّنْيَا حَسَنَةً وَفِي الْآخِرَةِ حَسَنَةً وَقِنَا عَذَابَ النَّارِ', 'count': 1, 'source': 'سورة البقرة: 201'},
          {'text': 'اللَّهُمَّ إِنِّي أَعُوذُ بِكَ مِنَ الْهَمِّ وَالْحَزَنِ، وَأَعُوذُ بِكَ مِنَ الْعَجْزِ وَالْكَسَلِ', 'count': 1, 'source': 'رواه البخاري'},
          {'text': 'لَا إِلَهَ إِلَّا أَنْتَ سُبْحَانَكَ إِنِّي كُنْتُ مِنَ الظَّالِمِينَ', 'count': 1, 'source': 'دعاء يونس عليه السلام'},
          {'text': 'رَبِّ اشْرَحْ لِي صَدْرِي وَيَسِّرْ لِي أَمْرِي', 'count': 1, 'source': 'سورة طه'},
          {'text': 'حَسْبُنَا اللَّهُ وَنِعْمَ الْوَكِيلُ', 'count': 1, 'source': 'رواه البخاري'},
        ];
    }
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        appBar: AppBar(
          title: Text(widget.title),
          centerTitle: true,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_rounded),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        body: ListView.builder(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          physics: const BouncingScrollPhysics(),
          itemCount: _adhkar.length,
          itemBuilder: (context, index) {
            return _AdhkarCardStateful(
              dhikr: _adhkar[index],
            );
          },
        ),
      ),
    );
  }
}

class _AdhkarCardStateful extends StatefulWidget {
  final Map<String, dynamic> dhikr;

  const _AdhkarCardStateful({required this.dhikr});

  @override
  State<_AdhkarCardStateful> createState() => _AdhkarCardStatefulState();
}

class _AdhkarCardStatefulState extends State<_AdhkarCardStateful> {
  late int _remaining;

  @override
  void initState() {
    super.initState();
    _remaining = widget.dhikr['count'] as int;
  }

  void _tap() {
    if (_remaining > 0) {
      HapticFeedback.lightImpact();
      setState(() => _remaining--);
    }
  }

  @override
  Widget build(BuildContext context) {
    final total = widget.dhikr['count'] as int;
    final progress = total > 0 ? (total - _remaining) / total : 1.0;
    final isDone = _remaining == 0;

    return GestureDetector(
      onTap: _tap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: isDone
              ? Theme.of(context).cardColor.withValues(alpha: 0.6)
              : Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: isDone
                ? Colors.green.withValues(alpha: 0.5)
                : Theme.of(context).dividerColor,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              widget.dhikr['text'],
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: isDone ? AppColors.textMuted : AppColors.textPrimary,
                height: 2,
              ),
              textAlign: TextAlign.center,
              textDirection: TextDirection.rtl,
            ),
            const SizedBox(height: 16),
            if ((widget.dhikr['source'] as String).isNotEmpty)
              Text(
                widget.dhikr['source'],
                style: const TextStyle(fontSize: 13, color: AppColors.textMuted),
                textAlign: TextAlign.center,
              ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  onPressed: () {
                    Share.share('${widget.dhikr['text']}\n\n${widget.dhikr['source']}');
                  },
                  icon: const Icon(Icons.share_rounded, color: AppColors.textMuted, size: 20),
                ),
                const SizedBox(width: 12),
                Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox(
                      width: 70,
                      height: 70,
                      child: CircularProgressIndicator(
                        value: progress,
                        strokeWidth: 5,
                        backgroundColor: Theme.of(context).dividerColor,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          isDone ? AppColors.success : AppColors.primary,
                        ),
                      ),
                    ),
                    Text(
                      isDone ? '✓' : '$_remaining',
                      style: TextStyle(
                        fontSize: isDone ? 28 : 24,
                        fontWeight: FontWeight.w800,
                        color: isDone ? AppColors.success : AppColors.primary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: 12),
                IconButton(
                  onPressed: () => setState(() => _remaining = widget.dhikr['count'] as int),
                  icon: const Icon(Icons.refresh_rounded, color: AppColors.textMuted, size: 20),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
