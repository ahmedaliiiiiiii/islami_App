// ignore_for_file: must_be_immutable, non_constant_identifier_names

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:islami/home_screen/hadith_tab/hadith_item.dart';
import 'package:islami/home_screen/hadith_tab/hadith_model.dart';
import 'package:islami/references/assetmanager.dart';
import 'package:islami/references/color_manager.dart';

class HadithTab extends StatefulWidget {
  const HadithTab({super.key});

  @override
  State<HadithTab> createState() => _HadithTabState();
}

class _HadithTabState extends State<HadithTab> {
  PageController controller = PageController(viewportFraction: 0.8);

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    readAhadithFile();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    return Scaffold(
      backgroundColor: ColorManager.background,
      body: Expanded(
        flex: 3,
        child: Stack(
          children: [
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: Image.asset(
                AssetManager.hadithBack,
                width: double.infinity,
                fit: BoxFit.cover,
              ),
            ),
            Column(
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 45),
                  child: Center(
                    child: Image.asset(
                      AssetManager.IslamiMosque,
                      fit: BoxFit.contain,
                      height: screenHeight * 0.2,
                      width: screenWidth * 0.7,
                    ),
                  ),
                ),
                Expanded(
                  child: PageView.builder(
                    controller: PageController(
                      viewportFraction: 0.85,
                      keepPage: false,
                    ),
                    itemBuilder: (context, index) => HadithItem(ahadith[index]),
                    scrollDirection: Axis.horizontal,
                    itemCount: ahadith.length,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  List<HadithModel> ahadith = [];

  readAhadithFile() async {
    String data = await rootBundle.loadString("assets/files/ahadeth.txt");
    List<String> HadithText = data.split("#");

    for (int i = 0; i < HadithText.length; i++) {
      List<String> HadihtLines = HadithText[i].trim().split("\n");
      String title = HadihtLines[0];
      HadihtLines.removeAt(0);
      String content = HadihtLines.join(" ");
      HadithModel hadithModel = HadithModel(title: title, content: content);
      ahadith.add(hadithModel);
    }
    setState(() {});
  }
}
