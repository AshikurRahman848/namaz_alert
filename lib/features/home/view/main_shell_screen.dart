import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:namaz_alert/core/constants/app_colors.dart';
import 'package:namaz_alert/features/group/view/groups_screen.dart';
import 'package:namaz_alert/features/hadith/view/hadith_screen.dart';
import 'package:namaz_alert/features/home/view/home_screen.dart';

class MainNavigationController extends GetxController {
  final RxInt currentIndex = 0.obs;

  void changeTab(int index) {
    currentIndex.value = index;
  }
}

class MainShellScreen extends StatelessWidget {
  const MainShellScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final navCtrl = Get.put(MainNavigationController(), permanent: true);

    const pages = [
      HomeScreen(),
      GroupsScreen(),
      HadithScreen(),
    ];

    return Obx(() => Scaffold(
          body: IndexedStack(
            index: navCtrl.currentIndex.value,
            children: pages,
          ),
          bottomNavigationBar: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.06),
                  blurRadius: 16,
                  offset: const Offset(0, -4),
                ),
              ],
            ),
            child: NavigationBarTheme(
              data: NavigationBarThemeData(
                labelTextStyle: WidgetStateProperty.resolveWith((states) {
                  final selected = states.contains(WidgetState.selected);
                  return GoogleFonts.nunito(
                    fontSize: 12,
                    fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                    color: selected ? AppColors.primary : AppColors.textGrey,
                  );
                }),
              ),
              child: NavigationBar(
                selectedIndex: navCtrl.currentIndex.value,
                onDestinationSelected: navCtrl.changeTab,
                backgroundColor: Colors.white,
                elevation: 0,
                height: 68,
                indicatorColor: AppColors.primary.withValues(alpha: 0.14),
                destinations: const [
                  NavigationDestination(
                    icon: Icon(Icons.home_outlined, color: AppColors.textGrey),
                    selectedIcon:
                        Icon(Icons.home_rounded, color: AppColors.primary),
                    label: 'হোম',
                  ),
                  NavigationDestination(
                    icon:
                        Icon(Icons.group_outlined, color: AppColors.textGrey),
                    selectedIcon:
                        Icon(Icons.group_rounded, color: AppColors.primary),
                    label: 'গ্রুপ',
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.menu_book_outlined,
                        color: AppColors.textGrey),
                    selectedIcon: Icon(Icons.menu_book_rounded,
                        color: AppColors.primary),
                    label: 'হাদিস',
                  ),
                ],
              ),
            ),
          ),
        ));
  }
}
