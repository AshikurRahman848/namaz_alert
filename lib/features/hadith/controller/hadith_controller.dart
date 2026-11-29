import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:namaz_alert/core/services/hadith_service.dart';
import 'package:namaz_alert/features/hadith/model/hadith_model.dart';

class HadithController extends GetxController {
  final RxList<HadithModel> allHadiths = <HadithModel>[].obs;
  final RxString selectedBook = 'all'.obs;
  final RxString searchQuery = ''.obs;
  final RxBool isLoadingMore = false.obs;
  final RxBool isSearchingApi = false.obs;

  static const List<Map<String, String>> bookFilters = [
    {'key': 'all', 'label': 'সবগুলো'},
    {'key': 'bukhari', 'label': 'সহীহ বুখারী'},
    {'key': 'muslim', 'label': 'সহীহ মুসলিম'},
    {'key': 'tirmidhi', 'label': 'তিরমিজি'},
    {'key': 'abudawud', 'label': 'আবু দাউদ'},
    {'key': 'nasai', 'label': 'নাসাঈ'},
  ];

  @override
  void onInit() {
    super.onInit();
    _loadInitialHadiths();
  }

  void _loadInitialHadiths() {
    final local = HadithService.getLocalHadiths(book: 'all');
    final cached = HadithService.getCachedHadiths();

    final map = <String, HadithModel>{};
    for (final h in local) {
      map['${_norm(h.book)}_${h.number}'] = h;
    }
    for (final h in cached) {
      map.putIfAbsent('${_norm(h.book)}_${h.number}', () => h);
    }
    allHadiths.assignAll(map.values.toList());
  }

  String _norm(String book) {
    if (book == 'tirmidzi') return 'tirmidhi';
    if (book == 'abu-daud') return 'abudawud';
    return book;
  }

  List<HadithModel> get filteredHadiths {
    final book = selectedBook.value;
    final query = searchQuery.value.trim().toLowerCase();

    return allHadiths.where((h) {
      final matchesBook = book == 'all' || _norm(h.book) == book;
      if (!matchesBook) return false;
      if (query.isEmpty) return true;

      return h.textBengali.toLowerCase().contains(query) ||
          h.text.toLowerCase().contains(query) ||
          h.bookDisplayName.toLowerCase().contains(query) ||
          h.number.toString() == query ||
          (h.chapter?.toLowerCase().contains(query) ?? false) ||
          (h.narrator?.toLowerCase().contains(query) ?? false);
    }).toList();
  }

  void selectBook(String bookKey) {
    selectedBook.value = bookKey;
  }

  void setSearchQuery(String query) {
    searchQuery.value = query;
  }

  /// Load more hadiths from the API for the currently selected book
  Future<void> loadMoreFromApi() async {
    if (isLoadingMore.value) return;
    isLoadingMore.value = true;
    try {
      final existingKeys =
          allHadiths.map((h) => '${_norm(h.book)}_${h.number}').toSet();
      final fetched = await HadithService.fetchHadithsFromApi(
        book: selectedBook.value,
        count: 6,
        excludeKeys: existingKeys,
      );

      if (fetched.isNotEmpty) {
        final map = <String, HadithModel>{};
        for (final h in allHadiths) {
          map['${_norm(h.book)}_${h.number}'] = h;
        }
        for (final h in fetched) {
          map['${_norm(h.book)}_${h.number}'] = h;
        }
        allHadiths.assignAll(map.values.toList());
        Get.snackbar(
          '✅ নতুন হাদিস যুক্ত হয়েছে',
          'API থেকে রেফারেন্সসহ ${fetched.length}টি নতুন হাদিস লোড করা হয়েছে',
          snackPosition: SnackPosition.BOTTOM,
          duration: const Duration(seconds: 2),
          margin: const EdgeInsets.all(16),
          borderRadius: 12,
          backgroundColor: const Color(0xFF1B5E20),
          colorText: Colors.white,
        );
      } else {
        Get.snackbar(
          'অফলাইন মোড',
          'ইন্টারনেট সংযোগ না থাকায় লোকাল হাদিস দেখানো হচ্ছে',
          snackPosition: SnackPosition.BOTTOM,
          duration: const Duration(seconds: 2),
          margin: const EdgeInsets.all(16),
          borderRadius: 12,
        );
      }
    } finally {
      isLoadingMore.value = false;
    }
  }

  /// Lookup a specific hadith number from API if user enters a number
  Future<void> searchExactNumber(int number) async {
    if (isSearchingApi.value || number <= 0) return;
    isSearchingApi.value = true;
    try {
      final targetBook =
          selectedBook.value == 'all' ? 'bukhari' : selectedBook.value;
      final fetched = await HadithService.fetchHadithByNumber(
        book: targetBook,
        number: number,
      );

      if (fetched != null) {
        final key = '${_norm(fetched.book)}_${fetched.number}';
        final exists =
            allHadiths.any((h) => '${_norm(h.book)}_${h.number}' == key);
        if (!exists) {
          allHadiths.insert(0, fetched);
        }
      } else {
        Get.snackbar(
          'পাওয়া যায়নি',
          '$targetBook বইয়ে হাদিস নং $number পাওয়া যায়নি',
          snackPosition: SnackPosition.BOTTOM,
          margin: const EdgeInsets.all(16),
          borderRadius: 12,
        );
      }
    } finally {
      isSearchingApi.value = false;
    }
  }
}
