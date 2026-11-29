import 'dart:math';
import 'package:dio/dio.dart';
import 'package:get_storage/get_storage.dart';
import 'package:namaz_alert/core/constants/app_constants.dart';
import 'package:namaz_alert/features/hadith/model/hadith_model.dart';

class HadithService {
  static final Dio _dio = Dio(BaseOptions(
    baseUrl: AppConstants.hadithApiBase,
    connectTimeout: const Duration(seconds: 5),
    receiveTimeout: const Duration(seconds: 5),
  ));

  static const String _cacheKey = 'cached_hadiths_v1';

  /// Supported books mapping: app key -> API edition slug
  static const Map<String, String> apiBookSlugs = {
    'bukhari': 'bukhari',
    'muslim': 'muslim',
    'tirmidhi': 'tirmidhi',
    'abudawud': 'abudawud',
    'nasai': 'nasai',
  };

  /// Curated authentic Hadiths with full references (always available offline)
  static const List<HadithModel> _curatedHadiths = [
    HadithModel(
      book: 'bukhari',
      number: 1,
      chapter: 'নিয়ত ও ঈমান',
      grade: 'সহীহ',
      narrator: 'হযরত উমর ইবনুল খাত্তাব (রা.)',
      text:
          'إِنَّمَا الأَعْمَالُ بِالنِّيَّاتِ، وَإِنَّمَا لِكُلِّ امْرِئٍ مَا نَوَى',
      textBengali:
          'রাসূলুল্লাহ সাল্লাল্লাহু আলাইহি ওয়াসাল্লাম বলেছেনঃ সকল কাজের ফলাফল নিয়তের উপর নির্ভরশীল। আর প্রত্যেক ব্যক্তি যা নিয়ত করবে তাই পাবে।',
    ),
    HadithModel(
      book: 'bukhari',
      number: 645,
      chapter: 'জামায়াতে নামাজ',
      grade: 'সহীহ',
      narrator: 'হযরত আব্দুল্লাহ ইবনে উমর (রা.)',
      text:
          'صَلاَةُ الْجَمَاعَةِ تَفْضُلُ صَلاَةَ الْفَذِّ بِسَبْعٍ وَعِشْرِينَ دَرَجَةً',
      textBengali:
          'রাসূলুল্লাহ সাল্লাল্লাহু আলাইহি ওয়াসাল্লাম বলেছেনঃ জামায়াতে সালাত আদায় করা একাকী সালাত আদায় করার চেয়ে ২৭ গুণ বেশি ফযীলতপূর্ণ।',
    ),
    HadithModel(
      book: 'bukhari',
      number: 528,
      chapter: 'নামাজের ফযীলত',
      grade: 'সহীহ',
      narrator: 'হযরত আবু হুরায়রা (রা.)',
      text:
          'أَرَأَيْتُمْ لَوْ أَنَّ نَهَرًا بِبَابِ أَحَدِكُمْ يَغْتَسِلُ فِيهِ كُلَّ يَوْمٍ خَمْسًا، مَا تَقُولُ ذَلِكَ يُبْقِي مِنْ دَرَنِهِ',
      textBengali:
          'তোমাদের কারো ঘরের সামনে যদি একটি নদী থাকে এবং সে তাতে প্রতিদিন পাঁচবার গোসল করে, তবে তার শরীরে কি কোনো ময়লা থাকবে? পাঁচ ওয়াক্ত সালাতের উদাহরণও অনুরূপ; এর মাধ্যমে আল্লাহ গুনাহসমূহ মুছে দেন।',
    ),
    HadithModel(
      book: 'muslim',
      number: 223,
      chapter: 'পবিত্রতা ও ওযু',
      grade: 'সহীহ',
      narrator: 'হযরত আবু মালিক আশআরী (রা.)',
      text: 'الطَّهُورُ شَطْرُ الإِيمَانِ وَالْحَمْدُ لِلَّهِ تَمْلأُ الْمِيزَانَ',
      textBengali:
          'রাসূলুল্লাহ সাল্লাল্লাহু আলাইহি ওয়াসাল্লাম বলেছেনঃ পবিত্রতা ঈমানের অর্ধেক এবং ‘আলহামদুলিল্লাহ’ মিযান বা পরিমাপের পাল্লা পূর্ণ করে দেয়।',
    ),
    HadithModel(
      book: 'muslim',
      number: 656,
      chapter: 'নামাজের সময়',
      grade: 'সহীহ',
      narrator: 'হযরত বুরায়দা (রা.)',
      text:
          'بَشِّرِ الْمَشَّائِينَ فِي الظُّلَمِ إِلَى الْمَسَاجِدِ بِالنُّورِ التَّامِّ يَوْمَ الْقِيَامَةِ',
      textBengali:
          'যারা রাতের অন্ধকারে (ফজর ও এশার সালাতের জন্য) মসজিদের দিকে হেঁটে যায়, তাদেরকে কিয়ামতের দিন পরিপূর্ণ নূরের সুসংবাদ দাও।',
    ),
    HadithModel(
      book: 'bukhari',
      number: 10,
      chapter: 'আখলাক ও চরিত্র',
      grade: 'সহীহ',
      narrator: 'হযরত আব্দুল্লাহ ইবনে আমর (রা.)',
      text: 'الْمُسْلِمُ مَنْ سَلِمَ الْمُسْلِمُونَ مِنْ لِسَانِهِ وَيَدِهِ',
      textBengali:
          'রাসূলুল্লাহ সাল্লাল্লাহু আলাইহি ওয়াসাল্লাম বলেছেনঃ প্রকৃত মুসলমান তো সেই ব্যক্তি যার জিহ্বা ও হাত থেকে অন্য মুসলমান নিরাপদ থাকে।',
    ),
    HadithModel(
      book: 'bukhari',
      number: 13,
      chapter: 'ঈমান ও ভ্রাতৃত্ব',
      grade: 'সহীহ',
      narrator: 'হযরত আনাস ইবনে মালিক (রা.)',
      text:
          'لاَ يُؤْمِنُ أَحَدُكُمْ حَتَّى يُحِبَّ لأَخِيهِ مَا يُحِبُّ لِنَفْسِهِ',
      textBengali:
          'রাসূলুল্লাহ সাল্লাল্লাহু আলাইহি ওয়াসাল্লাম বলেছেনঃ তোমাদের মধ্যে কেউ ততক্ষণ পর্যন্ত খাঁটি মুমিন হতে পারবে না, যতক্ষণ না সে তার ভাইয়ের জন্য তা ভালোবাসে যা সে নিজের জন্য ভালোবাসে।',
    ),
    HadithModel(
      book: 'bukhari',
      number: 5027,
      chapter: 'কুরআন শিক্ষা',
      grade: 'সহীহ',
      narrator: 'হযরত উসমান ইবনে আফফান (রা.)',
      text: 'خَيْرُكُمْ مَنْ تَعَلَّمَ الْقُرْآنَ وَعَلَّمَهُ',
      textBengali:
          'রাসূলুল্লাহ সাল্লাল্লাহু আলাইহি ওয়াসাল্লাম বলেছেনঃ তোমাদের মধ্যে সর্বোত্তম ব্যক্তি সে, যে নিজে কুরআন শিখে এবং অন্যকে তা শেখায়।',
    ),
    HadithModel(
      book: 'tirmidhi',
      number: 1956,
      chapter: 'সদাচরণ ও হাসি',
      grade: 'সহীহ',
      narrator: 'হযরত আবু যার গিফারী (রা.)',
      text: 'تَبَسُّمُكَ فِي وَجْهِ أَخِيكَ لَكَ صَدَقَةٌ',
      textBengali:
          'রাসূলুল্লাহ সাল্লাল্লাহু আলাইহি ওয়াসাল্লাম বলেছেনঃ তোমার ভাইয়ের মুখের দিকে তাকিয়ে তোমার মৃদু হাসাটাও একটি সাদাকাহ।',
    ),
    HadithModel(
      book: 'muslim',
      number: 2564,
      chapter: 'অন্তরের বিশুদ্ধতা',
      grade: 'সহীহ',
      narrator: 'হযরত আবু হুরায়রা (রা.)',
      text:
          'إِنَّ اللَّهَ لاَ يَنْظُرُ إِلَى صُوَرِكُمْ وَأَمْوَالِكُمْ وَلَكِنْ يَنْظُرُ إِلَى قُلُوبِكُمْ وَأَعْمَالِكُمْ',
      textBengali:
          'নিশ্চয়ই আল্লাহ তোমাদের চেহারা ও ধন-সম্পদের দিকে তাকান না, বরং তিনি তাকান তোমাদের অন্তর ও আমলের দিকে।',
    ),
    HadithModel(
      book: 'bukhari',
      number: 6018,
      chapter: 'কথাবার্তার আদব',
      grade: 'সহীহ',
      narrator: 'হযরত আবু হুরায়রা (রা.)',
      text:
          'مَنْ كَانَ يُؤْمِنُ بِاللَّهِ وَالْيَوْمِ الآخِرِ فَلْيَقُلْ خَيْرًا أَوْ لِيَصْمُتْ',
      textBengali:
          'যে ব্যক্তি আল্লাহ ও শেষ দিবসের প্রতি বিশ্বাস রাখে, সে যেন ভালো কথা বলে অথবা চুপ থাকে।',
    ),
    HadithModel(
      book: 'abudawud',
      number: 495,
      chapter: 'নামাজের গুরুত্ব',
      grade: 'সহীহ',
      narrator: 'হযরত আব্দুল্লাহ ইবনে আমর (রা.)',
      text: 'مُرُوا أَوْلاَدَكُمْ بِالصَّلاَةِ وَهُمْ أَبْنَاءُ سَبْعِ سِنِينَ',
      textBengali:
          'তোমরা তোমাদের সন্তানদের সাত বছর বয়সে সালাতের নির্দেশ দাও এবং দশ বছর বয়সে সালাতের জন্য শাসন করো।',
    ),
    HadithModel(
      book: 'tirmidhi',
      number: 413,
      chapter: 'নামাজের হিসাব',
      grade: 'সহীহ',
      narrator: 'হযরত আবু হুরায়রা (রা.)',
      text:
          'إِنَّ أَوَّلَ مَا يُحَاسَبُ بِهِ الْعَبْدُ يَوْمَ الْقِيَامَةِ مِنْ عَمَلِهِ صَلاَتُهُ',
      textBengali:
          'কিয়ামতের দিন বান্দার আমলসমূহের মধ্যে সর্বপ্রথম তার সালাতের হিসাব নেওয়া হবে। সালাত ঠিক থাকলে সে সফলকাম হবে।',
    ),
    HadithModel(
      book: 'nasai',
      number: 851,
      chapter: 'মসজিদ ও জামায়াত',
      grade: 'সহীহ',
      narrator: 'হযরত আবু দারদা (রা.)',
      text:
          'مَا مِنْ ثَلَاثَةٍ فِي قَرْيَةٍ وَلَا بَدْوٍ لَا تُقَامُ فِيهِمُ الصَّلَاةُ إِلَّا قَدِ اسْتَحْوَذَ عَلَيْهِمُ الشَّيْطَانُ',
      textBengali:
          'কোনো গ্রামে বা জনপদে তিনজন লোক থাকা সত্ত্বেও যদি সেখানে জামায়াতে সালাত কায়েম না করা হয়, তবে শয়তান তাদের উপর প্রভাব বিস্তার করে। অতএব তোমরা জামায়াতকে আঁকড়ে ধরো।',
    ),
    HadithModel(
      book: 'muslim',
      number: 2699,
      chapter: 'জ্ঞান ও সাহায্য',
      grade: 'সহীহ',
      narrator: 'হযরত আবু হুরায়রা (রা.)',
      text:
          'مَنْ نَفَّسَ عَنْ مُؤْمِنٍ كُرْبَةً مِنْ كُرَبِ الدُّنْيَا نَفَّسَ اللَّهُ عَنْهُ كُرْبَةً مِنْ كُرَبِ يَوْمِ الْقِيَامَةِ',
      textBengali:
          'যে ব্যক্তি কোনো মুমিনের দুনিয়াবী কোনো কষ্ট দূর করে দেয়, আল্লাহ তাআলা কিয়ামতের দিন তার কষ্টসমূহের মধ্য থেকে একটি কষ্ট দূর করে দেবেন।',
    ),
    HadithModel(
      book: 'bukhari',
      number: 6116,
      chapter: 'রাগ নিয়ন্ত্রণ',
      grade: 'সহীহ',
      narrator: 'হযরত আবু হুরায়রা (রা.)',
      text: 'لَا تَغْضَبْ، فَرَدَّدَ مِرَارًا، قَالَ: لَا تَغْضَبْ',
      textBengali:
          'এক ব্যক্তি নবীজী (সা.)-কে বলল, আমাকে উপদেশ দিন। তিনি বললেনঃ রাগ করো না। লোকটি কয়েকবার একই কথা জিজ্ঞেস করলে প্রতিবারই তিনি বললেনঃ রাগ করো না।',
    ),
  ];

  /// Return curated local hadiths (filtered optionally by book)
  static List<HadithModel> getLocalHadiths({String book = 'all'}) {
    if (book == 'all') return List<HadithModel>.from(_curatedHadiths);
    return _curatedHadiths
        .where((h) => _normalizeBook(h.book) == _normalizeBook(book))
        .toList();
  }

  static String _normalizeBook(String book) {
    if (book == 'tirmidzi') return 'tirmidhi';
    if (book == 'abu-daud') return 'abudawud';
    return book;
  }

  /// Read cached API hadiths from GetStorage
  static List<HadithModel> getCachedHadiths() {
    try {
      final raw = GetStorage().read(_cacheKey);
      if (raw is List) {
        return raw
            .map((e) => HadithModel.fromJson(Map<String, dynamic>.from(e)))
            .toList();
      }
    } catch (_) {}
    return [];
  }

  static Future<void> _saveToCache(List<HadithModel> list) async {
    try {
      // Keep up to 120 most recent cached hadiths
      final trimmed = list.take(120).map((e) => e.toJson()).toList();
      await GetStorage().write(_cacheKey, trimmed);
    } catch (_) {}
  }

  /// Fetch a specific hadith by book and number with Arabic + Bengali + Reference
  static Future<HadithModel?> fetchHadithByNumber({
    required String book,
    required int number,
  }) async {
    final slug = apiBookSlugs[_normalizeBook(book)] ?? 'bukhari';
    try {
      final benResp = await _dio.get('/editions/ben-$slug/$number.json');
      if (benResp.statusCode == 200 && benResp.data != null) {
        final hadiths = benResp.data['hadiths'] as List?;
        if (hadiths != null && hadiths.isNotEmpty) {
          final first = hadiths.first;
          final rawText = first['text']?.toString().trim() ?? '';
          if (rawText.isEmpty) return null;

          // Extract grade if provided by API
          String? gradeStr;
          final grades = first['grades'] as List?;
          if (grades != null && grades.isNotEmpty) {
            final g = grades.first['grade']?.toString();
            if (g != null && g.isNotEmpty) {
              gradeStr = g.toLowerCase().contains('sahih')
                  ? 'সহীহ'
                  : g.toLowerCase().contains('hasan')
                      ? 'হাসান'
                      : g;
            }
          }

          // Fetch Arabic edition in parallel/fallback
          String arabicText = '';
          try {
            final araResp = await _dio.get('/editions/ara-${slug}1/$number.json');
            if (araResp.statusCode == 200 && araResp.data != null) {
              final araList = araResp.data['hadiths'] as List?;
              if (araList != null && araList.isNotEmpty) {
                arabicText = araList.first['text']?.toString().trim() ?? '';
              }
            }
          } catch (_) {
            try {
              final araResp2 = await _dio.get('/editions/ara-$slug/$number.json');
              if (araResp2.statusCode == 200 && araResp2.data != null) {
                final araList = araResp2.data['hadiths'] as List?;
                if (araList != null && araList.isNotEmpty) {
                  arabicText = araList.first['text']?.toString().trim() ?? '';
                }
              }
            } catch (_) {}
          }

          return HadithModel(
            text: arabicText.isNotEmpty
                ? arabicText
                : 'قال رسول الله صلى الله عليه وسلم',
            textBengali: rawText,
            book: _normalizeBook(book),
            number: number,
            grade: gradeStr ?? (_normalizeBook(book) == 'bukhari' || _normalizeBook(book) == 'muslim' ? 'সহীহ' : null),
          );
        }
      }
    } catch (_) {}
    return null;
  }

  /// Fetch a batch of hadiths from API for a book and cache them
  static Future<List<HadithModel>> fetchHadithsFromApi({
    required String book,
    int count = 6,
    Set<String>? excludeKeys,
  }) async {
    final targetBook = book == 'all' ? 'bukhari' : _normalizeBook(book);
    final random = Random();
    final maxNumber = targetBook == 'bukhari'
        ? 2500
        : targetBook == 'muslim'
            ? 2000
            : 1500;

    final candidateNumbers = <int>{};
    int attempts = 0;
    while (candidateNumbers.length < count && attempts < count * 5) {
      attempts++;
      final num = random.nextInt(maxNumber) + 1;
      final key = '${targetBook}_$num';
      if (excludeKeys == null || !excludeKeys.contains(key)) {
        candidateNumbers.add(num);
      }
    }

    final results = await Future.wait(
      candidateNumbers
          .map((n) => fetchHadithByNumber(book: targetBook, number: n)),
    );

    final fetched = results.whereType<HadithModel>().toList();
    if (fetched.isNotEmpty) {
      final existingCache = getCachedHadiths();
      final merged = <String, HadithModel>{};
      for (final h in fetched) {
        merged['${_normalizeBook(h.book)}_${h.number}'] = h;
      }
      for (final h in existingCache) {
        merged.putIfAbsent('${_normalizeBook(h.book)}_${h.number}', () => h);
      }
      await _saveToCache(merged.values.toList());
    }
    return fetched;
  }

  /// Fetch a random hadith from CDN API, falling back to curated list
  static Future<HadithModel> fetchRandom() async {
    final random = Random();
    final hadithNumber = random.nextInt(100) + 1;

    final fetched =
        await fetchHadithByNumber(book: 'bukhari', number: hadithNumber);
    if (fetched != null) {
      return fetched;
    }

    // Curated offline fallback (never fails!)
    return _curatedHadiths[random.nextInt(_curatedHadiths.length)];
  }
}
