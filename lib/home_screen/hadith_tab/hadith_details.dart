// ignore_for_file: must_be_immutable

import 'package:flutter/material.dart';
import 'package:islami/home_screen/hadith_tab/hadith_model.dart';
import 'package:islami/references/assetmanager.dart';
import 'package:islami/references/color_manager.dart';
import 'package:islami/references/strings_manager.dart';

class HadithDetails extends StatelessWidget {
  final HadithModel hadithModel;
  final int? index; // Optional, to show Hadith number

  const HadithDetails({super.key, required this.hadithModel, this.index});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorManager.background,
      appBar: AppBar(
        scrolledUnderElevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: Icon(Icons.arrow_back, color: ColorManager.NavBarBack),
        ),
        title: Text(
          "${StringsManager.hadeeth} ${hadithModel.num}",
          style: TextStyle(
            color: ColorManager.NavBarBack,
            fontSize: 20,
            fontWeight: FontWeight.w800,
          ),
        ),
        backgroundColor: Colors.transparent,
        centerTitle: true,
        elevation: 0,
      ),
      body: Column(
        children: [
          // Header with decorative corners
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Image.asset(AssetManager.LeftGoldCorner, width: 40),
                Expanded(
                  child: Text(
                    hadithModel.title,
                    style: TextStyle(
                      color: ColorManager.NavBarBack,
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
                Image.asset(AssetManager.RigthGoldCorner, width: 40),
              ],
            ),
          ),

          // Hadith content
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: SingleChildScrollView(
                child: Text(
                  hadithModel.content,
                  style: TextStyle(
                    color: ColorManager.NavBarBack,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    height: 2.6,
                  ),
                  textAlign: TextAlign.center,
                  textDirection: TextDirection.rtl,
                ),
              ),
            ),
          ),

          // Bottom image
          Image.asset(
            AssetManager.BottomHdithMosque,
            fit: BoxFit.cover,
            width: double.infinity,
            height: 90,
          ),
        ],
      ),
    );
  }
}
