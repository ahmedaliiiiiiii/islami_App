// ignore_for_file: file_names

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:islami/home_screen/Quran_tab/sura_model.dart';
import 'package:islami/references/assetmanager.dart';
import 'package:islami/references/color_manager.dart';

import 'MostRecently.dart';
// Add this import

class SuraDetails extends StatefulWidget {
  static const String routeName = "/Sura_details";
  final SuraModel suraModel;

  const SuraDetails({super.key, required this.suraModel});

  @override
  State<SuraDetails> createState() => _SuraDetailsState();
}

class _SuraDetailsState extends State<SuraDetails> {
  String _content = 'Loading...';
  bool _isLoading = true;
  String _error = '';

  @override
  void initState() {
    super.initState();
    _loadSuraContent();
    _trackSuraView(); // Call the tracking function
  }

  Future<void> _trackSuraView() async {
    await MostRecentlyService.addRecentSura(widget.suraModel);
  }

  Future<void> _loadSuraContent() async {
    try {
      final content = await rootBundle.loadString(
        'assets/files/${widget.suraModel.suraNumber}.txt',
      );

      final lines = content.split('\n');

      final processedLines = lines.asMap().entries.map((entry) {
        final index = entry.key + 1;
        final cleanedLine = entry.value.replaceAll(RegExp(r' +'), ' ').trim();

        return '$cleanedLine [$index]';
      }).toList();

      final cleanedContent = processedLines.join(' ');

      setState(() {
        _content = cleanedContent;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = 'Error loading Sura: ${e.toString()}';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      backgroundColor: ColorManager.background,
      appBar: AppBar(
        centerTitle: true,
        scrolledUnderElevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.of(context).pop(),
          icon: Icon(Icons.arrow_back, color: ColorManager.NavBarBack),
        ),
        backgroundColor: ColorManager.background,
        title: Text(
          widget.suraModel.suraNameEn,
          style: TextStyle(
            color: ColorManager.NavBarBack,
            fontSize: 20,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Image.asset(AssetManager.LeftGoldCorner, width: 40),
                Expanded(
                  child: Text(
                    widget.suraModel.suraNameAr,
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
          Expanded(
            child: _isLoading
                ? const Center(
                    child: CircularProgressIndicator(
                      color: ColorManager.NavBarBack,
                    ),
                  )
                : _error.isNotEmpty
                ? Center(
                    child: Text(
                      _error,
                      style: TextStyle(
                        color: ColorManager.NavBarBack,
                        fontSize: 18,
                      ),
                    ),
                  )
                : Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: SingleChildScrollView(
                      child: Text(
                        _content,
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
