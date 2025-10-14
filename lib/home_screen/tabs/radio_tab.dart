// ignore_for_file: avoid_print

import 'package:flutter/material.dart';
import 'package:islami/references/assetmanager.dart';
import 'package:islami/references/color_manager.dart';
import 'package:islami/references/strings_manager.dart';

import '../../APIs/Radios.dart';
import '../../APIs/audio_player_service.dart';
import '../../APIs/radio_services.dart';

class RadioTab extends StatefulWidget {
  const RadioTab({super.key});

  @override
  State<RadioTab> createState() => _RadioTabState();
}

class _RadioTabState extends State<RadioTab> {
  List<Radios>? radios;
  bool isLoading = true;
  String error = '';
  Radios? currentlyPlaying;

  @override
  void initState() {
    super.initState();
    _loadRadios();
  }

  Future<void> _loadRadios() async {
    setState(() {
      isLoading = true;
      error = '';
    });

    try {
      final radioModel = await radioService.getRadios();
      setState(() {
        radios = radioModel?.radios?.cast<Radios>();
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        error = 'Failed to load radios. Please check your internet connection.';
        isLoading = false;
      });
    }
  }

  void _playRadio(Radios radio) {
    setState(() {
      if (currentlyPlaying?.id == radio.id) {
        currentlyPlaying = null;
        audioPlayerService.stop();
      } else {
        currentlyPlaying = radio;
        audioPlayerService.playRadio(radio.url!);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    return Scaffold(
      backgroundColor: ColorManager.background,
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              ColorManager.NavBarBack.withOpacity(0.3),
              ColorManager.background,
              ColorManager.background,
            ],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header with mosque image
                Center(
                  child: Image.asset(
                    AssetManager.IslamiMosque,
                    fit: BoxFit.contain,
                    height: screenHeight * 0.2,
                    width: screenWidth * 0.7,
                  ),
                ),
                const SizedBox(height: 20),

                // Title
                Center(
                  child: Text(
                    StringsManager.radio,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: 10),

                // Subtitle
                Center(
                  child: Text(
                    'Listen to Quranic Recitations',
                    style: TextStyle(color: Colors.white70, fontSize: 16),
                  ),
                ),
                const SizedBox(height: 30),

                // Radio Stations List
                if (isLoading)
                  Expanded(
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          CircularProgressIndicator(
                            color: ColorManager.NavBarBack,
                          ),
                          SizedBox(height: 16),
                          Text(
                            'Loading radio stations...',
                            style: TextStyle(color: Colors.white),
                          ),
                        ],
                      ),
                    ),
                  )
                else if (error.isNotEmpty)
                  Expanded(
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.error_outline,
                            color: Colors.white,
                            size: 48,
                          ),
                          SizedBox(height: 16),
                          Text(
                            error,
                            style: TextStyle(color: Colors.white),
                            textAlign: TextAlign.center,
                          ),
                          SizedBox(height: 16),
                          ElevatedButton(
                            onPressed: _loadRadios,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: ColorManager.NavBarBack,
                              foregroundColor: Colors.white,
                            ),
                            child: Text('Retry'),
                          ),
                        ],
                      ),
                    ),
                  )
                else if (radios == null || radios!.isEmpty)
                  Expanded(
                    child: Center(
                      child: Text(
                        'No radio stations available',
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                  )
                else
                  Expanded(
                    child: ListView.builder(
                      physics: ScrollPhysics(parent: BouncingScrollPhysics()),
                      itemCount: radios!.length,
                      itemBuilder: (context, index) {
                        final radio = radios![index];
                        final isPlaying = currentlyPlaying?.id == radio.id;

                        return _RadioStationCard(
                          radio: radio,
                          isPlaying: isPlaying,
                          onTap: () => _playRadio(radio),
                        );
                      },
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RadioStationCard extends StatelessWidget {
  final Radios radio;
  final bool isPlaying;
  final VoidCallback onTap;

  const _RadioStationCard({
    required this.radio,
    required this.isPlaying,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 6),
      decoration: BoxDecoration(
        color: ColorManager.NavBarBack.withOpacity(0.8),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 6,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                // Play/Pause Button
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: isPlaying ? Colors.green : Colors.white24,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.3),
                        blurRadius: 4,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Icon(
                    isPlaying ? Icons.pause : Icons.play_arrow,
                    color: Colors.white,
                    size: 24,
                  ),
                ),
                SizedBox(width: 16),

                // Radio Station Info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        radio.name ?? 'Unknown Station',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      SizedBox(height: 4),
                      // Text(
                      //   'Station ID: ${radio.id}',
                      //   style: TextStyle(color: Colors.white70, fontSize: 14),
                      // ),
                    ],
                  ),
                ),

                // Radio Icon Indicator
                Icon(
                  Icons.radio,
                  color: isPlaying ? Colors.green : Colors.white54,
                  size: 24,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
