// ignore_for_file: non_constant_identifier_names, deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:islami/home_screen/Quran_tab/Quran_tab.dart';
import 'package:islami/home_screen/hadith_tab/hadith_tab.dart';
import 'package:islami/home_screen/tabs/radio_tab.dart';
import 'package:islami/home_screen/tabs/sebha_tab.dart';
import 'package:islami/home_screen/tabs/times_tab.dart';
import 'package:islami/references/color_manager.dart';
import 'package:islami/references/strings_manager.dart';

import 'references/assetmanager.dart';

class HomeScreen extends StatefulWidget {
  static const String routeName = "/home";

  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Widget> tabs = [
    QuranTab(),
    HadithTab(),
    SebhaTab(),
    RadioTab(),
    TimesTab(),
  ];

  int SelectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorManager.background,
      bottomNavigationBar: NavigationBar(
        indicatorColor: ColorManager.IconNavBack.withOpacity(0.6),
        backgroundColor: ColorManager.NavBarBack,
        onDestinationSelected: (newIndex) {
          setState(() {
            SelectedIndex = newIndex;
          });
        },
        selectedIndex: SelectedIndex,
        labelBehavior: NavigationDestinationLabelBehavior.onlyShowSelected,
        destinations: [
          NavigationDestination(
            icon: SvgPicture.asset(AssetManager.Quran),
            label: StringsManager.Quran,
            selectedIcon: SvgPicture.asset(AssetManager.QuranSelected),
          ),
          NavigationDestination(
            icon: SvgPicture.asset(AssetManager.Hadeeth),
            label: StringsManager.hadeeth,
            selectedIcon: SvgPicture.asset(AssetManager.HadeethSelected),
          ),
          NavigationDestination(
            icon: SvgPicture.asset(AssetManager.Sebha),
            label: StringsManager.sebha,
            selectedIcon: SvgPicture.asset(AssetManager.SebhaSelected),
          ),
          NavigationDestination(
            icon: SvgPicture.asset(AssetManager.Redio),
            label: StringsManager.radio,
            selectedIcon: SvgPicture.asset(AssetManager.RadioSelected),
          ),
          NavigationDestination(
            icon: SvgPicture.asset(AssetManager.Time),
            label: StringsManager.time,
            selectedIcon: SvgPicture.asset(AssetManager.TimeSelected),
          ),
        ],
      ),
      body: tabs[SelectedIndex],
    );
  }
}
