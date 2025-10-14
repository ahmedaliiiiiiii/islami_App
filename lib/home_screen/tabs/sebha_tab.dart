import 'package:flutter/material.dart';
import 'package:islami/references/AssetManager.dart';

class SebhaTab extends StatefulWidget {
  const SebhaTab({super.key});

  @override
  State<SebhaTab> createState() => _SebhaTabState();
}

class _SebhaTabState extends State<SebhaTab>
    with SingleTickerProviderStateMixin {
  int counter = 0;
  late AnimationController _controller;
  late Animation<double> _rotationAnimation;
  String currentDhikr = "سبحان الله";
  final List<String> dhikrList = ["سبحان الله", "الحمدلله", "الله اكبر"];

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _rotationAnimation = Tween<double>(
      begin: 0,
      end: 0.2,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _incrementCounter() {
    setState(() {
      counter++;
      final dhikrIndex = (counter ~/ 30) % dhikrList.length;
      currentDhikr = dhikrList[dhikrIndex];
      _controller.forward().then((_) => _controller.reverse());
    });
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    final isPortrait = screenSize.height > screenSize.width;
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: LayoutBuilder(
        builder: (context, constraints) {
          return Stack(
            children: [
              // Background Image
              Positioned.fill(
                child: Image.asset(AssetManager.sebhaBack, fit: BoxFit.cover),
              ),

              // Gradient overlay
              Positioned.fill(
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        const Color(0xFF202020).withOpacity(0.7),
                        const Color(0xFF202020),
                      ],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      transform: const GradientRotation(0.7),
                    ),
                  ),
                ),
              ),

              // Main content
              SingleChildScrollView(
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: isPortrait ? 60 : screenSize.width * 0.2,
                    vertical: isPortrait ? 33 : 20,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(
                        height: isPortrait ? null : screenSize.height * 0.1,
                      ),
                      Image.asset(
                        AssetManager.IslamiMosque,
                        fit: BoxFit.contain,
                        height: screenHeight * 0.2,
                        width: screenWidth * 0.7,
                      ),
                      SizedBox(height: isPortrait ? 20 : 10),
                      FittedBox(
                        child: const Text(
                          "سَبِّحِ اسْمَ رَبِّكَ الأعلى",
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 36,
                            color: Colors.white,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                      SizedBox(height: isPortrait ? 110 : 50),

                      // Interactive Sebha
                      GestureDetector(
                        onTap: _incrementCounter,
                        child: Stack(
                          alignment: Alignment.topCenter,
                          clipBehavior: Clip.none,
                          children: [
                            // Sebha Body
                            RotationTransition(
                              turns: _rotationAnimation,
                              child: Image.asset(
                                AssetManager.sebhabody,
                                width: isPortrait
                                    ? null
                                    : screenSize.width * 0.4,
                                fit: BoxFit.contain,
                              ),
                            ),

                            // Rotating Sebha Head
                            Positioned(
                              top: isPortrait ? -75 : -40,
                              child: Image.asset(
                                AssetManager.SebhaHead,
                                height: isPortrait ? 86 : 60,
                                width: isPortrait ? 145 : 100,
                                fit: BoxFit.contain,
                              ),
                            ),

                            // Dhikr Text
                            Positioned(
                              top: isPortrait ? 90 : 60,
                              child: FittedBox(
                                child: Text(
                                  currentDhikr,
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: isPortrait ? 36 : 24,
                                    fontWeight: FontWeight.w700,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ),
                            ),

                            // Counter
                            Positioned(
                              top: isPortrait ? 160 : 100,
                              child: Text(
                                "${counter % 30}",
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: isPortrait ? 36 : 24,
                                  fontWeight: FontWeight.w700,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: isPortrait ? 0 : 20),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
