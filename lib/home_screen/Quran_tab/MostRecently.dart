// ignore_for_file: file_names

import 'package:flutter/material.dart';
import 'package:islami/home_screen/Quran_tab/Sura_details.dart';
import 'package:islami/home_screen/Quran_tab/sura_model.dart';
import 'package:islami/references/color_manager.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../references/AppConstants.dart';

class MostRecently extends StatelessWidget {
  final String suraName;
  final String verseNumber;
  final String pageNumber;

  const MostRecently({
    super.key,
    required this.suraName,
    required this.verseNumber,
    required this.pageNumber,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 270,
      height: 130,
      decoration: BoxDecoration(
        color: ColorManager.NavBarBack,
        borderRadius: BorderRadius.circular(16),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () {
          final sura = surasList.firstWhere(
            (s) => s.suraNameEn == suraName,
            orElse: () => surasList[0],
          );
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => SuraDetails(suraModel: sura),
            ),
          );
        },
        child: Stack(
          children: [
            Positioned(
              right: 10,
              top: 10,
              bottom: 10,
              child: Image.asset(
                "assets/images/Quran_images/mostRe_image.png",
                fit: BoxFit.contain,
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  Text(
                    suraName,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    "Verse: $verseNumber",
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.8),
                      fontSize: 14,
                    ),
                  ),
                  Text(
                    "Page: $pageNumber",
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.8),
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class MostRecentlyService {
  static const String _key = 'most_recent_suras';
  static const int _maxItems = 5; // Show last 5 viewed Surahs

  static Future<void> addRecentSura(SuraModel sura) async {
    final prefs = await SharedPreferences.getInstance();
    final recentItems = await getRecentSuras();

    // Remove if already exists to avoid duplicates
    recentItems.removeWhere((item) => item.suraNumber == sura.suraNumber);

    // Add to beginning
    recentItems.insert(0, sura);

    // Keep only the most recent items
    if (recentItems.length > _maxItems) {
      recentItems.removeRange(_maxItems, recentItems.length);
    }

    // Save to storage
    final encodedList = recentItems
        .map(
          (sura) =>
              '${sura.suraNumber}|${sura.suraNameEn}|${sura.suraNameAr}|${sura.versesNumber}',
        )
        .toList();

    await prefs.setStringList(_key, encodedList);
  }

  static Future<List<SuraModel>> getRecentSuras() async {
    final prefs = await SharedPreferences.getInstance();
    final encodedList = prefs.getStringList(_key) ?? [];

    return encodedList.map((item) {
      final parts = item.split('|');
      return SuraModel(
        suraNumber: int.parse(parts[0]),
        suraNameEn: parts[1],
        suraNameAr: parts[2],
        versesNumber: parts[3],
      );
    }).toList();
  }
}
