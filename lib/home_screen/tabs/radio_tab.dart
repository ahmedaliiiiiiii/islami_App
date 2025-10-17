// ignore_for_file: avoid_print, unused_element, unused_local_variable

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:islami/references/assetmanager.dart';
import 'package:islami/references/color_manager.dart';
import 'package:islami/references/strings_manager.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../APIs/Radios.dart';
import '../../APIs/audio_manager.dart';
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
  bool isPlaying = false;
  bool isBuffering = false;

  // في _RadioTabState - تحديث دالة التشغيل
  Future<void> _playRadio(Radios radio) async {
    // تحديث الواجهة فوراً
    setState(() {
      isBuffering = true;
      currentlyPlaying = radio;
    });

    // عرض رسالة فورية
    _showRadioSnackBar('🎵 جاري التشغيل...');

    try {
      // إيقاف أي محطة سابقة بسرعة
      if (audioPlayerService.isPlaying) {
        await audioPlayerService.stop();
        await Future.delayed(const Duration(milliseconds: 50)); // تأخير أقل
      }

      // تشغيل المحطة
      await audioPlayerService.playRadio(radio.url!);

      // تحديث الواجهة فوراً
      setState(() {
        isBuffering = false;
        isPlaying = true;
      });

      _showRadioSnackBar('✅ ${radio.name}');
    } catch (e) {
      setState(() {
        isBuffering = false;
        isPlaying = false;
        currentlyPlaying = null;
      });

      _showRadioSnackBar('❌ فشل التشغيل - جاري محطة بديلة', isError: true);

      // محاولة محطة بديلة سريعة
      await _tryQuickAlternative();
    }
  }

  // دالة المحطات البديلة السريعة
  Future<void> _tryQuickAlternative() async {
    try {
      final defaultStations = [
        "https://mbcquran.ice.infomaniak.ch/mbcquran.aac",
        "https://radio.maspero.eg/radio/8000/radio.mp3",
        "https://stream-158.zeno.fm/0v7a2tyh8hquv",
      ];

      for (String url in defaultStations) {
        try {
          _showRadioSnackBar('🔄 جاري محطة بديلة...');
          await audioPlayerService.playRadio(url);

          setState(() {
            currentlyPlaying = Radios(
              id: 999,
              name: "📻 القرآن الكريم",
              url: url,
            );
            isBuffering = false;
            isPlaying = true;
          });

          _showRadioSnackBar('✅ تم التشغيل بالمحطة البديلة');
          return;
        } catch (e) {
          continue; // جرب المحطة التالية
        }
      }

      throw Exception('All stations failed');
    } catch (e) {
      _showRadioSnackBar('❌ فشل جميع المحطات', isError: true);
    }
  }

  // دالة لعرض SnackBar
  void _showRadioSnackBar(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(isError ? Icons.error : Icons.radio, color: Colors.white),
            const SizedBox(width: 8),
            Expanded(
              child: Text(message, style: const TextStyle(color: Colors.white)),
            ),
          ],
        ),
        backgroundColor: isError ? Colors.red : ColorManager.NavBarBack,
        duration: isError
            ? const Duration(seconds: 4)
            : const Duration(seconds: 3),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  // دالة لتحديث AudioManager وعرض SnackBar
  void _updateAudioState(bool playing, String? radioName) {
    audioManager.updateRadioState(
      isPlaying: playing,
      radioName: radioName,
      radioUrl: currentlyPlaying?.url,
    );

    if (playing && radioName != null) {
      _showRadioSnackBar('🔊 جاري تشغيل: $radioName');
    } else if (!playing) {
      _showRadioSnackBar('⏹️ تم إيقاف الراديو');
    }
  }

  @override
  void initState() {
    super.initState();
    _checkPermissions();
    _loadRadios();
    _setupAudioListeners();
    _syncWithAudioManager();
  }

  void _syncWithAudioManager() {
    // إذا كان هناك راديو شغال بالفعل، تحديث الحالة المحلية
    if (audioManager.isPlaying && audioManager.currentRadioUrl != null) {
      setState(() {
        isPlaying = true;
        // حاول العثور على المحطة في القائمة
        if (radios != null) {
          for (var radio in radios!) {
            if (radio.url == audioManager.currentRadioUrl) {
              currentlyPlaying = radio;
              break;
            }
          }
        }
        // إذا لم نجد المحطة في القائمة، أنشئ محطة افتراضية
        currentlyPlaying ??= Radios(
          id: 0,
          name: audioManager.currentRadioName ?? 'راديو إسلامي',
          url: audioManager.currentRadioUrl!,
        );
      });
    }
  }

  void _setupAudioListeners() {
    audioPlayerService.audioPlayer.onPlayerStateChanged.listen((state) {
      if (mounted) {
        setState(() {
          isPlaying = state == PlayerState.playing;
          isBuffering = state == PlayerState.playing && !isPlaying;
        });

        if (state == PlayerState.playing) {
          _updateAudioState(true, currentlyPlaying?.name);
        } else if (state == PlayerState.stopped) {
          _updateAudioState(false, null);
        }
      }
    });

    audioPlayerService.audioPlayer.onPlayerComplete.listen((event) {
      if (mounted) {
        setState(() {
          isPlaying = false;
          currentlyPlaying = null;
        });
        _updateAudioState(false, null);
      }
    });
  }

  // دالة لمحاولة تشغيل محطة بديلة
  Future<void> _tryAlternativeRadio(Radios failedRadio) async {
    try {
      // البحث عن محطة بديلة من نفس النوع
      if (radios != null) {
        for (var radio in radios!) {
          if (radio.id != failedRadio.id &&
              radio.url != null &&
              radio.url!.contains('mbcquran')) {
            _showRadioSnackBar('🔄 جاري تشغيل محطة بديلة...');

            setState(() {
              currentlyPlaying = radio;
            });

            await audioPlayerService.playRadio(radio.url!);

            setState(() {
              isBuffering = false;
            });
            return;
          }
        }
      }

      // إذا لم تنجح المحاولة، استخدم المحطات الافتراضية
      _showRadioSnackBar('🔄 جاري تشغيل محطة MBC القرآن...');
      final defaultRadio = Radios(
        id: 999,
        name: "📻 القرآن الكريم - MBC",
        url: "https://mbcquran.ice.infomaniak.ch/mbcquran.aac",
      );

      setState(() {
        currentlyPlaying = defaultRadio;
      });

      await audioPlayerService.playRadio(defaultRadio.url!);

      setState(() {
        isBuffering = false;
      });
    } catch (e) {
      _showRadioSnackBar('❌ فشل تشغيل جميع المحطات', isError: true);
      setState(() {
        currentlyPlaying = null;
        isPlaying = false;
        isBuffering = false;
      });
      _updateAudioState(false, null);
    }
  }

  Future<void> _stopRadio() async {
    try {
      await audioPlayerService.stop();
      setState(() {
        isPlaying = false;
        currentlyPlaying = null;
        isBuffering = false;
      });
      _updateAudioState(false, null);
    } catch (e) {
      print('Error stopping radio: $e');
      _showRadioSnackBar('❌ خطأ في إيقاف الراديو', isError: true);
    }
  }

  Future<void> _checkPermissions() async {
    try {
      var audioStatus = await Permission.audio.request();
      var storageStatus = await Permission.storage.request();

      if (await Permission.notification.isDenied) {
        await Permission.notification.request();
      }
    } catch (e) {
      print('❌ خطأ في الصلاحيات: $e');
    }
  }

  Future<void> _loadRadios() async {
    setState(() {
      isLoading = true;
      error = '';
    });

    try {
      final radiosList = await radioService.getRadios();
      setState(() {
        radios = radiosList;
        isLoading = false;
      });

      // بعد تحميل المحطات، حاول المزامنة مع AudioManager
      _syncWithAudioManager();
    } catch (e) {
      setState(() {
        error = 'فشل تحميل المحطات الإذاعية. يرجى التحقق من اتصال الإنترنت.';
        isLoading = false;
      });
      _showRadioSnackBar('❌ فشل تحميل المحطات', isError: true);
    }
  }

  bool _isValidRadioUrl(String url) {
    return url.startsWith('http') &&
        url.isNotEmpty &&
        !url.contains('undefined') &&
        url.length > 10;
  }

  void _showError(String message) {
    setState(() {
      error = message;
      isBuffering = false;
    });

    _showRadioSnackBar(message, isError: true);

    Future.delayed(const Duration(seconds: 5), () {
      if (mounted && error == message) {
        setState(() {
          error = '';
        });
      }
    });
  }

  void _retryLoading() {
    _loadRadios();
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
                Center(
                  child: Image.asset(
                    AssetManager.IslamiMosque,
                    fit: BoxFit.contain,
                    height: screenHeight * 0.2,
                    width: screenWidth * 0.7,
                  ),
                ),
                const SizedBox(height: 20),

                Center(
                  child: Text(
                    StringsManager.radio,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: 10),

                Center(
                  child: Text(
                    'استمع إلى تلاوات القرآن الكريم',
                    style: TextStyle(color: Colors.white70, fontSize: 16),
                  ),
                ),
                const SizedBox(height: 30),

                if (error.isNotEmpty)
                  Container(
                    width: double.infinity,
                    margin: const EdgeInsets.only(bottom: 16),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.red.withOpacity(0.8),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.error_outline, color: Colors.white),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            error,
                            style: const TextStyle(color: Colors.white),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close, color: Colors.white),
                          onPressed: () {
                            setState(() {
                              error = '';
                            });
                          },
                        ),
                      ],
                    ),
                  ),

                if (isLoading)
                  Expanded(
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          CircularProgressIndicator(
                            color: ColorManager.NavBarBack,
                          ),
                          const SizedBox(height: 16),
                          const Text(
                            'جاري تحميل المحطات الإذاعية...',
                            style: TextStyle(color: Colors.white),
                          ),
                        ],
                      ),
                    ),
                  )
                else if (radios == null || radios!.isEmpty)
                  Expanded(
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.radio, color: Colors.white54, size: 64),
                          const SizedBox(height: 16),
                          const Text(
                            'لا توجد محطات إذاعية متاحة',
                            style: TextStyle(color: Colors.white),
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton(
                            onPressed: _retryLoading,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: ColorManager.NavBarBack,
                              foregroundColor: Colors.white,
                            ),
                            child: const Text('إعادة المحاولة'),
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  Expanded(
                    child: ListView.builder(
                      physics: const BouncingScrollPhysics(),
                      itemCount: radios!.length,
                      itemBuilder: (context, index) {
                        final radio = radios![index];
                        final isThisPlaying =
                            currentlyPlaying?.id == radio.id && isPlaying;
                        final isThisBuffering =
                            currentlyPlaying?.id == radio.id && isBuffering;

                        return _RadioStationCard(
                          radio: radio,
                          isPlaying: isThisPlaying,
                          isBuffering: isThisBuffering,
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

  @override
  void dispose() {
    // لا نوقف الصوت هنا حتى يظل شغال عند التنقل بين التبويبات
    super.dispose();
  }
}

class _RadioStationCard extends StatelessWidget {
  final Radios radio;
  final bool isPlaying;
  final bool isBuffering;
  final VoidCallback onTap;

  const _RadioStationCard({
    required this.radio,
    required this.isPlaying,
    required this.isBuffering,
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
            offset: const Offset(0, 3),
          ),
        ],
        border: isPlaying ? Border.all(color: Colors.green, width: 2) : null,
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
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: isPlaying
                        ? Colors.green
                        : isBuffering
                        ? Colors.orange
                        : Colors.white24,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.3),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Icon(
                    isBuffering
                        ? Icons.refresh
                        : isPlaying
                        ? Icons.pause
                        : Icons.play_arrow,
                    color: Colors.white,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        radio.name ?? 'محطة إذاعية',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      if (radio.url != null)
                        Text(
                          _getRadioType(radio.url!),
                          style: TextStyle(color: Colors.white70, fontSize: 12),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                    ],
                  ),
                ),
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

  String _getRadioType(String url) {
    if (url.contains('.mp3')) return 'MP3';
    if (url.contains('.aac')) return 'AAC';
    if (url.contains('.m3u8')) return 'HLS';
    if (url.contains('.pls')) return 'PLS';
    return 'بث مباشر';
  }
}
