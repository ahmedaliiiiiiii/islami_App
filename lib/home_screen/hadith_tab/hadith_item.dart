// ignore_for_file: must_be_immutable

import 'package:flutter/material.dart';
import 'package:islami/home_screen/hadith_tab/hadith_details.dart';
import 'package:islami/home_screen/hadith_tab/hadith_model.dart';
import 'package:islami/references/AssetManager.dart';
import 'package:islami/references/color_manager.dart';

class HadithItem extends StatelessWidget {
  HadithModel hadithModel;

  HadithItem(this.hadithModel, {super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 20),
      decoration: BoxDecoration(
        color: ColorManager.NavBarBack,
        borderRadius: BorderRadius.circular(20),
      ),
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => HadithDetails(hadithModel: hadithModel),
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(5),
          child: Column(
            mainAxisSize: MainAxisSize.min, // prevents forced expansion
            children: [
              // Top row with corners and title
              Padding(
                padding: const EdgeInsets.only(left: 8, top: 5, right: 8),
                child: Row(
                  children: [
                    Expanded(
                      child: Align(
                        alignment: Alignment.topLeft,
                        child: Image.asset(AssetManager.LeftHadithCorner),
                      ),
                    ),
                    Text(
                      hadithModel.title,
                      style: TextStyle(
                        color: ColorManager.background,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Expanded(
                      child: Align(
                        alignment: Alignment.topRight,
                        child: Image.asset(AssetManager.RightHadithCorner),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 4.5),

              // Scrollable hadith text area
              Flexible(
                child: Stack(
                  children: [
                    Center(child: Image.asset(AssetManager.HadithCardBack)),
                    SingleChildScrollView(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 30,
                          vertical: 10,
                        ),
                        child: Text(
                          hadithModel.content.trim(),
                          style: TextStyle(
                            color: ColorManager.background,
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            height: 1.5,
                          ),
                          maxLines: 10,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                          textDirection: TextDirection.rtl,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Bottom mosque image
              Image.asset(
                AssetManager.BottomHdithMosque,
                fit: BoxFit.cover,
                width: double.infinity,
                height: 70,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
