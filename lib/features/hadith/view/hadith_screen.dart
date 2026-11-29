import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:namaz_alert/core/constants/app_colors.dart';
import 'package:namaz_alert/features/hadith/controller/hadith_controller.dart';
import 'package:namaz_alert/features/hadith/model/hadith_model.dart';

class HadithScreen extends StatefulWidget {
  const HadithScreen({super.key});

  @override
  State<HadithScreen> createState() => _HadithScreenState();
}

class _HadithScreenState extends State<HadithScreen> {
  final TextEditingController _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final hadithCtrl = Get.put(HadithController());

    return Scaffold(
      backgroundColor: const Color(0xFFF0F4F0),
      body: RefreshIndicator(
        color: AppColors.primary,
        onRefresh: hadithCtrl.loadMoreFromApi,
        child: CustomScrollView(
          slivers: [
            // ── Header App Bar ──────────────────────────────────────────
            SliverAppBar(
              expandedHeight: 150,
              floating: false,
              pinned: true,
              backgroundColor: const Color(0xFF1B5E20),
              flexibleSpace: FlexibleSpaceBar(
                background: Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Color(0xFF0D3B1A), Color(0xFF2E7D32)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  child: Stack(
                    children: [
                      const Positioned(
                        right: -16,
                        top: -16,
                        child: Opacity(
                          opacity: 0.08,
                          child: Icon(Icons.menu_book_rounded,
                              size: 150, color: Colors.white),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 70, 20, 18),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Text(
                              'হাদিস শরীফ 📖',
                              style: GoogleFonts.nunito(
                                color: Colors.white,
                                fontSize: 25,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            Text(
                              'রেফারেন্সসহ সহীহ হাদিস সংগ্রহ (Local + API)',
                              style: GoogleFonts.nunito(
                                color: Colors.white70,
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                Obx(() => IconButton(
                      tooltip: 'API থেকে নতুন হাদিস আনুন',
                      onPressed: hadithCtrl.isLoadingMore.value
                          ? null
                          : hadithCtrl.loadMoreFromApi,
                      icon: hadithCtrl.isLoadingMore.value
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(Icons.cloud_download_outlined,
                              color: Colors.white),
                    )),
                const SizedBox(width: 4),
              ],
            ),

            // ── Search & Book Filter Bar ────────────────────────────────
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
                child: Column(
                  children: [
                    // Search Input
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.04),
                            blurRadius: 10,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Obx(() {
                        final hasQuery =
                            hadithCtrl.searchQuery.value.isNotEmpty;
                        return TextField(
                          controller: _searchCtrl,
                          onChanged: hadithCtrl.setSearchQuery,
                          decoration: InputDecoration(
                            hintText: 'হাদিস, বিষয় বা হাদিস নম্বর লিখুন...',
                            hintStyle: GoogleFonts.nunito(
                              fontSize: 13,
                              color: AppColors.textGrey,
                            ),
                            prefixIcon: const Icon(Icons.search_rounded,
                                color: AppColors.primary),
                            suffixIcon: hasQuery
                                ? IconButton(
                                    icon: const Icon(Icons.close_rounded,
                                        size: 18, color: AppColors.textGrey),
                                    onPressed: () {
                                      _searchCtrl.clear();
                                      hadithCtrl.setSearchQuery('');
                                    },
                                  )
                                : null,
                            border: InputBorder.none,
                            contentPadding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 14),
                          ),
                        );
                      }),
                    ),

                    // Exact Number API Search Hint
                    Obx(() {
                      final numQuery =
                          int.tryParse(hadithCtrl.searchQuery.value.trim());
                      if (numQuery == null || numQuery <= 0) {
                        return const SizedBox.shrink();
                      }
                      return Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: SizedBox(
                          width: double.infinity,
                          child: OutlinedButton.icon(
                            onPressed: hadithCtrl.isSearchingApi.value
                                ? null
                                : () => hadithCtrl.searchExactNumber(numQuery),
                            icon: hadithCtrl.isSearchingApi.value
                                ? const SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(
                                        strokeWidth: 2),
                                  )
                                : const Icon(Icons.travel_explore_rounded,
                                    size: 18),
                            label: Text(
                              'API থেকে হাদিস নং $numQuery খুঁজুন',
                              style: GoogleFonts.nunito(
                                  fontWeight: FontWeight.w700),
                            ),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppColors.primary,
                              side: const BorderSide(color: AppColors.primary),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                        ),
                      );
                    }),

                    const SizedBox(height: 12),

                    // Book Filter Chips
                    SizedBox(
                      height: 38,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: HadithController.bookFilters.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 8),
                        itemBuilder: (context, index) {
                          final item = HadithController.bookFilters[index];
                          final key = item['key']!;
                          final label = item['label']!;
                          return Obx(() {
                            final isSelected =
                                hadithCtrl.selectedBook.value == key;
                            return ChoiceChip(
                              label: Text(
                                label,
                                style: GoogleFonts.nunito(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: isSelected
                                      ? Colors.white
                                      : AppColors.textDark,
                                ),
                              ),
                              selected: isSelected,
                              onSelected: (_) => hadithCtrl.selectBook(key),
                              selectedColor: AppColors.primary,
                              backgroundColor: Colors.white,
                              side: BorderSide(
                                color: isSelected
                                    ? AppColors.primary
                                    : Colors.grey.shade300,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(20),
                              ),
                              showCheckmark: false,
                            );
                          });
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // ── Hadith List ─────────────────────────────────────────────
            Obx(() {
              final list = hadithCtrl.filteredHadiths;
              if (list.isEmpty) {
                return SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(32),
                    child: Column(
                      children: [
                        Icon(Icons.menu_book_outlined,
                            size: 56, color: Colors.grey.shade400),
                        const SizedBox(height: 12),
                        Text(
                          'কোনো হাদিস পাওয়া যায়নি',
                          style: GoogleFonts.nunito(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textGrey,
                          ),
                        ),
                        const SizedBox(height: 12),
                        ElevatedButton.icon(
                          onPressed: hadithCtrl.loadMoreFromApi,
                          icon: const Icon(Icons.cloud_download_outlined,
                              size: 18),
                          label: const Text('API থেকে হাদিস লোড করুন'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }

              return SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      if (index == list.length) {
                        return _LoadMoreButton(hadithCtrl: hadithCtrl);
                      }
                      return _HadithCard(hadith: list[index]);
                    },
                    childCount: list.length + 1,
                  ),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}

class _HadithCard extends StatelessWidget {
  final HadithModel hadith;
  const _HadithCard({required this.hadith});

  void _copyHadith(BuildContext context) {
    final buffer = StringBuffer();
    if (hadith.text.isNotEmpty) {
      buffer.writeln(hadith.text);
      buffer.writeln();
    }
    if (hadith.textBengali.isNotEmpty) {
      buffer.writeln(hadith.textBengali);
      buffer.writeln();
    }
    buffer.write('— ${hadith.referenceText}');
    if (hadith.grade != null) {
      buffer.write(' (${hadith.grade})');
    }

    Clipboard.setData(ClipboardData(text: buffer.toString()));
    Get.snackbar(
      '📋 কপি সম্পন্ন',
      'রেফারেন্সসহ হাদিসটি ক্লিপবোর্ডে কপি করা হয়েছে',
      snackPosition: SnackPosition.BOTTOM,
      duration: const Duration(seconds: 2),
      margin: const EdgeInsets.all(16),
      borderRadius: 12,
      backgroundColor: AppColors.primary,
      colorText: Colors.white,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.06),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(
          color: AppColors.primary.withValues(alpha: 0.08),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // ── Reference & Grade Header ─────────────────────────────────
          Wrap(
            spacing: 8,
            runSpacing: 6,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.bookmark_rounded,
                        size: 14, color: AppColors.primary),
                    const SizedBox(width: 5),
                    Text(
                      hadith.referenceText,
                      style: GoogleFonts.nunito(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (hadith.chapter != null && hadith.chapter!.isNotEmpty)
                    Container(
                      margin: const EdgeInsets.only(right: 6),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.amber.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        hadith.chapter!,
                        style: GoogleFonts.nunito(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: Colors.amber.shade900,
                        ),
                      ),
                    ),
                  if (hadith.grade != null && hadith.grade!.isNotEmpty)
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.green.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        hadith.grade!,
                        style: GoogleFonts.nunito(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: Colors.green.shade800,
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),

          // ── Arabic Text ──────────────────────────────────────────────
          if (hadith.text.isNotEmpty) ...[
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFF7FAF7),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                hadith.text,
                textAlign: TextAlign.right,
                textDirection: TextDirection.rtl,
                style: const TextStyle(
                  fontSize: 18,
                  height: 1.75,
                  color: Color(0xFF1B5E20),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],

          // ── Bengali Translation ──────────────────────────────────────
          if (hadith.textBengali.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(
              hadith.textBengali,
              style: GoogleFonts.nunito(
                fontSize: 14.5,
                height: 1.55,
                color: AppColors.textDark,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],

          const SizedBox(height: 12),
          const Divider(height: 1),
          const SizedBox(height: 8),

          // ── Footer: Narrator + Copy Button ───────────────────────────
          Row(
            children: [
              Expanded(
                child: Text(
                  hadith.narrator != null && hadith.narrator!.isNotEmpty
                      ? 'বর্ণনাকারী: ${hadith.narrator}'
                      : 'রেফারেন্স: ${hadith.referenceText}',
                  style: GoogleFonts.nunito(
                    fontSize: 11.5,
                    color: AppColors.textGrey,
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              TextButton.icon(
                onPressed: () => _copyHadith(context),
                icon: const Icon(Icons.copy_rounded, size: 15),
                label: Text(
                  'কপি',
                  style: GoogleFonts.nunito(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.primary,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _LoadMoreButton extends StatelessWidget {
  final HadithController hadithCtrl;
  const _LoadMoreButton({required this.hadithCtrl});

  @override
  Widget build(BuildContext context) {
    return Obx(() => Padding(
          padding: const EdgeInsets.only(top: 6, bottom: 12),
          child: SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: hadithCtrl.isLoadingMore.value
                  ? null
                  : hadithCtrl.loadMoreFromApi,
              icon: hadithCtrl.isLoadingMore.value
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.refresh_rounded, size: 20),
              label: Text(
                hadithCtrl.isLoadingMore.value
                    ? 'API থেকে লোড হচ্ছে...'
                    : 'API থেকে আরও হাদিস লোড করুন',
                style: GoogleFonts.nunito(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ),
        ));
  }
}
