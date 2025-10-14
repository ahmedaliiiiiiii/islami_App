// ignore_for_file: non_constant_identifier_names

import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:islami/home_screen/Quran_tab/Quran_tab.dart';
import 'package:islami/home_screen/hadith_tab/hadith_tab.dart';
import 'package:islami/home_screen/tabs/radio_tab.dart';
import 'package:islami/home_screen/tabs/sebha_tab.dart';
import 'package:islami/home_screen/tabs/times_tab.dart';
import 'package:islami/references/assetmanager.dart';
import 'package:islami/references/color_manager.dart';
import 'package:islami/references/responsive_manager.dart';
import 'package:islami/references/strings_manager.dart';

class HomeScreen extends StatefulWidget {
  static const String routeName = "/home";

  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Widget> tabs = [
    const QuranTab(),
    const HadithTab(),
    const SebhaTab(),
    const RadioTab(),
    const TimesTab(),
  ];

  int SelectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    ResponsiveManager.init(context);

    return Scaffold(
      backgroundColor: ColorManager.background,
      bottomNavigationBar: _buildResponsiveNavigationBar(),
      body: tabs[SelectedIndex],
    );
  }

  Widget _buildResponsiveNavigationBar() {
    if (ResponsiveManager.isDesktop) {
      // Desktop: Side Navigation
      return NavigationRail(
        selectedIndex: SelectedIndex,
        onDestinationSelected: (newIndex) {
          setState(() {
            SelectedIndex = newIndex;
          });
        },
        backgroundColor: ColorManager.NavBarBack,
        selectedIconTheme: IconThemeData(color: Colors.white),
        unselectedIconTheme: IconThemeData(color: Colors.white70),
        labelType: NavigationRailLabelType.all,
        destinations: [
          NavigationRailDestination(
            icon: SvgPicture.asset(AssetManager.Quran, width: 24, height: 24),
            selectedIcon: SvgPicture.asset(
              AssetManager.QuranSelected,
              width: 24,
              height: 24,
            ),
            label: Text(StringsManager.Quran),
          ),
          NavigationRailDestination(
            icon: SvgPicture.asset(AssetManager.Hadeeth, width: 24, height: 24),
            selectedIcon: SvgPicture.asset(
              AssetManager.HadeethSelected,
              width: 24,
              height: 24,
            ),
            label: Text(StringsManager.hadeeth),
          ),
          NavigationRailDestination(
            icon: SvgPicture.asset(AssetManager.Sebha, width: 24, height: 24),
            selectedIcon: SvgPicture.asset(
              AssetManager.SebhaSelected,
              width: 24,
              height: 24,
            ),
            label: Text(StringsManager.sebha),
          ),
          NavigationRailDestination(
            icon: SvgPicture.asset(AssetManager.Redio, width: 24, height: 24),
            selectedIcon: SvgPicture.asset(
              AssetManager.RadioSelected,
              width: 24,
              height: 24,
            ),
            label: Text(StringsManager.radio),
          ),
          NavigationRailDestination(
            icon: SvgPicture.asset(AssetManager.Time, width: 24, height: 24),
            selectedIcon: SvgPicture.asset(
              AssetManager.TimeSelected,
              width: 24,
              height: 24,
            ),
            label: Text(StringsManager.time),
          ),
        ],
      );
    } else {
      // Mobile/Tablet: Bottom Navigation
      return NavigationBar(
        indicatorColor: ColorManager.IconNavBack.withOpacity(0.6),
        backgroundColor: ColorManager.NavBarBack,
        onDestinationSelected: (newIndex) {
          setState(() {
            SelectedIndex = newIndex;
          });
        },
        selectedIndex: SelectedIndex,
        labelBehavior: ResponsiveManager.isTablet
            ? NavigationDestinationLabelBehavior.alwaysShow
            : NavigationDestinationLabelBehavior.onlyShowSelected,
        destinations: [
          NavigationDestination(
            icon: SvgPicture.asset(AssetManager.Quran, width: 24, height: 24),
            label: StringsManager.Quran,
            selectedIcon: SvgPicture.asset(
              AssetManager.QuranSelected,
              width: 24,
              height: 24,
            ),
          ),
          NavigationDestination(
            icon: SvgPicture.asset(AssetManager.Hadeeth, width: 24, height: 24),
            label: StringsManager.hadeeth,
            selectedIcon: SvgPicture.asset(
              AssetManager.HadeethSelected,
              width: 24,
              height: 24,
            ),
          ),
          NavigationDestination(
            icon: SvgPicture.asset(AssetManager.Sebha, width: 24, height: 24),
            label: StringsManager.sebha,
            selectedIcon: SvgPicture.asset(
              AssetManager.SebhaSelected,
              width: 24,
              height: 24,
            ),
          ),
          NavigationDestination(
            icon: SvgPicture.asset(AssetManager.Redio, width: 24, height: 24),
            label: StringsManager.radio,
            selectedIcon: SvgPicture.asset(
              AssetManager.RadioSelected,
              width: 24,
              height: 24,
            ),
          ),
          NavigationDestination(
            icon: SvgPicture.asset(AssetManager.Time, width: 24, height: 24),
            label: StringsManager.time,
            selectedIcon: SvgPicture.asset(
              AssetManager.TimeSelected,
              width: 24,
              height: 24,
            ),
          ),
        ],
      );
    }
  }
}
