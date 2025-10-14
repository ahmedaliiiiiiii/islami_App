// ignore_for_file: file_names, unrelated_type_equality_checks
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:islami/home_screen/Quran_tab/MostRecently.dart';
import 'package:islami/home_screen/Quran_tab/sura_model.dart';
import 'package:islami/home_screen/Quran_tab/sura_widget.dart';
import 'package:islami/references/assetmanager.dart';
import 'package:islami/references/color_manager.dart';
import 'package:islami/references/strings_manager.dart';

import '../../references/AppConstants.dart';

class QuranTab extends StatefulWidget {
  const QuranTab({super.key});

  @override
  State<QuranTab> createState() => _QuranTabState();
}

class _QuranTabState extends State<QuranTab> {
  final TextEditingController _searchController = TextEditingController();

  List<SuraModel> filteredSuras = [];
  List<SuraModel> mostRecentSuras = [];

  @override
  void initState() {
    super.initState();
    filteredSuras = List.from(surasList);
    _loadRecentSuras();
  }

  /// Refresh the entire screen (both sura list and most recent)
  Future<void> _refreshAll() async {
    await _loadRecentSuras();
    setState(() {
      filteredSuras = List.from(surasList);
      _searchController.clear();
    });
  }

  Future<void> _loadRecentSuras() async {
    final recent = await MostRecentlyService.getRecentSuras();
    setState(() {
      mostRecentSuras = recent;
    });
  }

  void _filterSuras(String query) {
    setState(() {
      if (query.isEmpty) {
        filteredSuras = List.from(surasList);
      } else {
        final isNumeric = int.tryParse(query) != null;
        filteredSuras = surasList.where((sura) {
          final enMatch = sura.suraNameEn.toLowerCase().contains(
            query.toLowerCase(),
          );
          final arMatch = sura.suraNameAr.contains(query);
          final numMatch = isNumeric && sura.suraNumber == int.tryParse(query);
          return enMatch || arMatch || numMatch;
        }).toList();
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    final isPortrait = screenSize.height > screenSize.width;
    final isSearching = _searchController.text.isNotEmpty;
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    return Scaffold(
      resizeToAvoidBottomInset: false,
      backgroundColor: ColorManager.background,
      body: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(AssetManager.QuranBack, fit: BoxFit.cover),
          ),
          SafeArea(
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: isPortrait ? 20 : screenSize.width * 0.1,
              ),
              child: Column(
                children: [
                  const SizedBox(height: 20),
                  Center(
                    child: Image.asset(
                      AssetManager.IslamiMosque,
                      fit: BoxFit.contain,
                      height: screenHeight * 0.2,
                      width: screenWidth * 0.7,
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Search bar
                  TextField(
                    controller: _searchController,
                    onChanged: _filterSuras,
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      prefixIcon: Padding(
                        padding: const EdgeInsets.all(12.0),
                        child: SvgPicture.asset(
                          AssetManager.QuranSelected,
                          height: 28,
                          width: 28,
                          colorFilter: ColorFilter.mode(
                            ColorManager.NavBarBack,
                            BlendMode.srcIn,
                          ),
                        ),
                      ),
                      hintText: 'Sura Name',
                      hintStyle: TextStyle(
                        color: Colors.white.withOpacity(0.7),
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                      filled: true,
                      fillColor: ColorManager.background.withOpacity(0.7),

                      // Border لما يكون الـ TextField مش مركز عليه
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide(
                          color: ColorManager.NavBarBack,
                          width: 2,
                        ),
                      ),

                      // Border لما يكون الـ TextField مركز عليه
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide(
                          color: ColorManager.NavBarBack,
                          width: 2,
                        ),
                      ),

                      suffixIcon: _searchController.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(
                                Icons.clear,
                                color: Colors.white,
                              ),
                              onPressed: () {
                                _searchController.clear();
                                _filterSuras('');
                              },
                            )
                          : null,
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Show "Most Recently" only if not searching
                  if (!isSearching) ...[
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        StringsManager.MostRecently,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: isPortrait ? 16 : 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      height: isPortrait ? 150 : 120,
                      child: mostRecentSuras.isEmpty
                          ? const Center(
                              child: Text(
                                "No recently viewed Surahs",
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                ),
                              ),
                            )
                          : ListView.builder(
                              physics: ScrollPhysics(
                                parent: BouncingScrollPhysics(),
                              ),
                              scrollDirection: Axis.horizontal,
                              itemCount: mostRecentSuras.length,
                              itemBuilder: (context, index) {
                                final sura = mostRecentSuras[index];
                                return Padding(
                                  padding: EdgeInsets.only(
                                    left: index == 0 ? 8 : 0,
                                    right: 8,
                                  ),
                                  child: MostRecently(
                                    suraName: sura.suraNameEn,
                                    verseNumber: sura.versesNumber,
                                    pageNumber: "${sura.suraNumber}",
                                  ),
                                );
                              },
                            ),
                    ),
                    const SizedBox(height: 20),
                  ],

                  // Sura List
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      StringsManager.SuraList,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: isPortrait ? 16 : 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),

                  Expanded(
                    child: RefreshIndicator(
                      color: ColorManager.NavBarBack,
                      backgroundColor: ColorManager.background,
                      onRefresh: _refreshAll,
                      child: ListView.separated(
                        physics: ScrollPhysics(parent: BouncingScrollPhysics()),
                        itemCount: filteredSuras.length,
                        separatorBuilder: (context, index) => Divider(
                          color: Colors.white.withOpacity(0.5),
                          height: 1,
                          thickness: 1.5,
                        ),
                        itemBuilder: (context, index) {
                          final sura = filteredSuras[index];
                          return Container(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Padding(
                                    padding: const EdgeInsets.only(right: 5),
                                    child: SuraWidget(suraModel: sura),
                                  ),
                                ),
                                Container(
                                  width: 100,
                                  padding: const EdgeInsets.only(right: 12),
                                  child: Text(
                                    sura.suraNameAr,
                                    style: const TextStyle(
                                      fontSize: 20,
                                      color: Colors.white,
                                      fontWeight: FontWeight.w700,
                                    ),
                                    textAlign: TextAlign.end,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
