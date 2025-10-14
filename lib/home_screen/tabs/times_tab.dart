import 'package:flutter/material.dart';
import 'package:islami/references/color_manager.dart';
import 'package:islami/references/strings_manager.dart';

import '../../APIs/prayer_time_model.dart';
import '../../APIs/prayer_times_service.dart';
import '../../references/AssetManager.dart';
import '../../references/responsive_manager.dart';

class TimesTab extends StatefulWidget {
  const TimesTab({super.key});

  @override
  State<TimesTab> createState() => _TimesTabState();
}

class _TimesTabState extends State<TimesTab> {
  List<PrayerTime> _prayerTimes = [];
  String _currentCity = 'جاري تحديد الموقع...';
  String _currentDate = 'جاري التحميل...';
  String _currentHijriDate = '';
  NextPrayerInfo? _nextPrayerInfo;
  bool _isLoading = true;
  String _error = '';

  @override
  void initState() {
    super.initState();
    _loadPrayerTimes();
  }

  Future<void> _loadPrayerTimes() async {
    setState(() {
      _isLoading = true;
      _error = '';
    });

    try {
      final prayerData = await prayerTimesService.getPrayerTimes();
      _processPrayerData(prayerData);
    } catch (e) {
      setState(() {
        _error =
            'تعذر تحميل أوقات الصلاة. تأكد من اتصال الإنترنت وخدمة الموقع.';
        _isLoading = false;
      });
    }
  }

  void _processPrayerData(Map<String, dynamic> prayerData) {
    try {
      final timings = Map<String, String>.from(prayerData['timings']);
      final date = prayerData['date']['readable'] ?? '';
      final hijriDate = prayerData['date']['hijri']['readable'] ?? '';
      final city = prayerData['city'] ?? 'موقعك الحالي';

      final List<PrayerTime> times = [
        PrayerTime(
          name: 'الفجر',
          englishName: 'Fajr',
          time: _formatTimeForDisplay(timings['Fajr']!),
          time24h: timings['Fajr']!,
        ),
        PrayerTime(
          name: 'الشروق',
          englishName: 'Sunrise',
          time: _formatTimeForDisplay(timings['Sunrise']!),
          time24h: timings['Sunrise']!,
        ),
        PrayerTime(
          name: 'الظهر',
          englishName: 'Dhuhr',
          time: _formatTimeForDisplay(timings['Dhuhr']!),
          time24h: timings['Dhuhr']!,
        ),
        PrayerTime(
          name: 'العصر',
          englishName: 'Asr',
          time: _formatTimeForDisplay(timings['Asr']!),
          time24h: timings['Asr']!,
        ),
        PrayerTime(
          name: 'المغرب',
          englishName: 'Maghrib',
          time: _formatTimeForDisplay(timings['Maghrib']!),
          time24h: timings['Maghrib']!,
        ),
        PrayerTime(
          name: 'العشاء',
          englishName: 'Isha',
          time: _formatTimeForDisplay(timings['Isha']!),
          time24h: timings['Isha']!,
        ),
      ];

      final nextPrayer = _getNextPrayerInfo(times);

      setState(() {
        _prayerTimes = times;
        _currentCity = city;
        _currentDate = date;
        _currentHijriDate = hijriDate;
        _nextPrayerInfo = nextPrayer;
        _isLoading = false;
      });

      _startRemainingTimeUpdates();
    } catch (e) {
      setState(() {
        _error = 'خطأ في معالجة بيانات أوقات الصلاة';
        _isLoading = false;
      });
    }
  }

  String _formatTimeForDisplay(String apiTime) {
    try {
      final time = apiTime.split(' ')[0];
      final parts = time.split(':');
      int hour = int.parse(parts[0]);
      final minute = parts[1];

      if (apiTime.toUpperCase().contains('PM') && hour != 12) {
        hour += 12;
      } else if (apiTime.toUpperCase().contains('AM') && hour == 12) {
        hour = 0;
      }

      if (hour == 0) {
        return '12:$minute ص';
      } else if (hour == 12) {
        return '12:$minute م';
      } else if (hour > 12) {
        return '${hour - 12}:$minute م';
      } else {
        return '$hour:$minute ص';
      }
    } catch (e) {
      return apiTime;
    }
  }

  NextPrayerInfo _getNextPrayerInfo(List<PrayerTime> times) {
    final now = DateTime.now();

    for (int i = 0; i < times.length; i++) {
      final prayerDateTime = _parseApiTimeToDateTime(times[i].time24h);
      if (prayerDateTime.isAfter(now)) {
        final difference = prayerDateTime.difference(now);
        return NextPrayerInfo(
          name: times[i].name,
          exactTime: times[i].time,
          remainingTime: _formatDuration(difference),
          isTomorrow: false,
        );
      }
    }

    final fajrTime = _parseApiTimeToDateTime(times[0].time24h);
    final tomorrowFajr = fajrTime.add(const Duration(days: 1));
    final difference = tomorrowFajr.difference(now);

    return NextPrayerInfo(
      name: '${times[0].name} (غداً)',
      exactTime: times[0].time,
      remainingTime: _formatDuration(difference),
      isTomorrow: true,
    );
  }

  DateTime _parseApiTimeToDateTime(String apiTime) {
    final time = apiTime.split(' ')[0];
    final parts = time.split(':');
    final now = DateTime.now();

    int hour = int.parse(parts[0]);
    final minute = int.parse(parts[1]);

    if (apiTime.toUpperCase().contains('PM') && hour != 12) {
      hour += 12;
    } else if (apiTime.toUpperCase().contains('AM') && hour == 12) {
      hour = 0;
    }

    return DateTime(now.year, now.month, now.day, hour, minute);
  }

  String _formatDuration(Duration duration) {
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);
    final seconds = duration.inSeconds.remainder(60);

    if (hours > 0) {
      return '$hours ساعة $minutes دقيقة $seconds ثانية';
    } else if (minutes > 0) {
      return '$minutes دقيقة $seconds ثانية';
    } else {
      return '$seconds ثانية';
    }
  }

  void _startRemainingTimeUpdates() {
    Future.delayed(const Duration(seconds: 1), () {
      if (mounted && !_isLoading && _error.isEmpty) {
        setState(() {
          _nextPrayerInfo = _getNextPrayerInfo(_prayerTimes);
        });
        _startRemainingTimeUpdates();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    ResponsiveManager.init(context);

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
            padding: ResponsiveManager.getResponsivePadding(),
            child: Column(
              children: [
                _buildHeader(),
                SizedBox(height: ResponsiveManager.safeBlockVertical * 2),
                _buildTitle(),
                SizedBox(height: ResponsiveManager.safeBlockVertical),
                if (_isLoading) _buildLoadingWidget(),
                if (_error.isNotEmpty) _buildErrorWidget(),
                if (!_isLoading && _error.isEmpty) _buildContent(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Center(
      child: Column(
        children: [
          Image.asset(
            AssetManager.IslamiMosque,
            fit: BoxFit.contain,
            height: ResponsiveManager.getResponsiveValue(
              mobile: ResponsiveManager.screenHeight * 0.12,
              // tablet: ResponsiveManager.screenHeight * 0.15,
              // desktop: ResponsiveManager.screenHeight * 0.18,
            ),
            width: ResponsiveManager.getResponsiveValue(
              mobile: ResponsiveManager.screenWidth * 0.7,
              // tablet: ResponsiveManager.screenWidth * 0.6,
              // desktop: ResponsiveManager.screenWidth * 0.5,
            ),
          ),
          SizedBox(height: ResponsiveManager.safeBlockVertical),
          Text(
            'أوقات الصلاة',
            style: TextStyle(
              color: ColorManager.white70,
              fontSize: ResponsiveManager.getResponsiveFontSize(24),
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTitle() {
    return Text(
      StringsManager.time,
      style: TextStyle(
        color: ColorManager.white70,
        fontSize: ResponsiveManager.getResponsiveFontSize(20),
        fontWeight: FontWeight.w500,
      ),
    );
  }

  Widget _buildLoadingWidget() {
    return Expanded(
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Center(
              child: Column(
                children: [
                  CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(
                      ColorManager.NavBarBack,
                    ),
                    strokeWidth: 3,
                  ),
                  SizedBox(height: ResponsiveManager.safeBlockVertical * 3),
                  Text(
                    'جاري تحميل أوقات الصلاة...',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: ResponsiveManager.getResponsiveFontSize(18),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),

            // SizedBox(height: ResponsiveManager.safeBlockVertical),
            // Text(
            //   'يتم تحديد موقعك الحالي',
            //   style: TextStyle(
            //     color: ColorManager.white70,
            //     fontSize: ResponsiveManager.getResponsiveFontSize(14),
            //   ),
            // ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorWidget() {
    return Expanded(
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.location_off,
              color: ColorManager.white70,
              size: ResponsiveManager.getResponsiveFontSize(64),
            ),
            SizedBox(height: ResponsiveManager.safeBlockVertical * 2),
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: ResponsiveManager.safeBlockHorizontal * 6,
              ),
              child: Text(
                _error,
                style: TextStyle(
                  color: ColorManager.white70,
                  fontSize: ResponsiveManager.getResponsiveFontSize(16),
                  height: 1.5,
                ),
                textAlign: TextAlign.center,
              ),
            ),
            SizedBox(height: ResponsiveManager.safeBlockVertical * 3),
            ElevatedButton.icon(
              onPressed: _loadPrayerTimes,
              style: ElevatedButton.styleFrom(
                backgroundColor: ColorManager.NavBarBack,
                foregroundColor: ColorManager.white70,
                padding: EdgeInsets.symmetric(
                  horizontal: ResponsiveManager.safeBlockHorizontal * 4,
                  vertical: ResponsiveManager.safeBlockVertical * 1.5,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              icon: Icon(
                Icons.refresh,
                size: ResponsiveManager.getResponsiveFontSize(20),
              ),
              label: Text(
                'إعادة المحاولة',
                style: TextStyle(
                  fontSize: ResponsiveManager.getResponsiveFontSize(16),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContent() {
    return Expanded(
      child: Column(
        children: [
          _buildLocationDateInfo(),
          SizedBox(height: ResponsiveManager.safeBlockVertical * 3),
          if (_nextPrayerInfo != null) _buildNextPrayerCard(),
          SizedBox(height: ResponsiveManager.safeBlockVertical * 3),
          _buildPrayerTimesList(),
        ],
      ),
    );
  }

  Widget _buildLocationDateInfo() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(ResponsiveManager.safeBlockHorizontal * 3),
      decoration: BoxDecoration(
        color: ColorManager.white70.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: ColorManager.white70.withOpacity(0.2)),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    Icon(
                      Icons.location_on,
                      color: ColorManager.white70,
                      size: ResponsiveManager.getResponsiveFontSize(18),
                    ),
                    SizedBox(width: ResponsiveManager.safeBlockHorizontal),
                    Expanded(
                      child: Text(
                        _currentCity,
                        style: TextStyle(
                          color: ColorManager.white70,
                          fontSize: ResponsiveManager.getResponsiveFontSize(16),
                          fontWeight: FontWeight.w600,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Icon(
                      Icons.calendar_today,
                      color: ColorManager.white70,
                      size: ResponsiveManager.getResponsiveFontSize(16),
                    ),
                    SizedBox(width: ResponsiveManager.safeBlockHorizontal),
                    Expanded(
                      child: Text(
                        _currentDate,
                        style: TextStyle(
                          color: ColorManager.white70,
                          fontSize: ResponsiveManager.getResponsiveFontSize(14),
                        ),
                        textAlign: TextAlign.end,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (_currentHijriDate.isNotEmpty) ...[
            SizedBox(height: ResponsiveManager.safeBlockVertical),
            Text(
              _currentHijriDate,
              style: TextStyle(
                color: ColorManager.NavBarBack,
                fontSize: ResponsiveManager.getResponsiveFontSize(14),
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildNextPrayerCard() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(ResponsiveManager.safeBlockHorizontal * 4),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            ColorManager.NavBarBack.withOpacity(0.9),
            ColorManager.NavBarBack.withOpacity(0.7),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            '🕌 الصلاة القادمة',
            style: TextStyle(
              color: ColorManager.white70,
              fontSize: ResponsiveManager.getResponsiveFontSize(18),
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: ResponsiveManager.safeBlockVertical * 1.5),
          Text(
            _nextPrayerInfo!.name,
            style: TextStyle(
              color: ColorManager.white70,
              fontSize: ResponsiveManager.getResponsiveFontSize(28),
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: ResponsiveManager.safeBlockVertical),
          Text(
            '⏰ ${_nextPrayerInfo!.exactTime}',
            style: TextStyle(
              color: ColorManager.white70,
              fontSize: ResponsiveManager.getResponsiveFontSize(18),
              fontWeight: FontWeight.w500,
            ),
          ),
          SizedBox(height: ResponsiveManager.safeBlockVertical * 1.5),
          Container(
            padding: EdgeInsets.symmetric(
              horizontal: ResponsiveManager.safeBlockHorizontal * 3,
              vertical: ResponsiveManager.safeBlockVertical,
            ),
            decoration: BoxDecoration(
              color: ColorManager.white70.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              '⏳ ${_nextPrayerInfo!.remainingTime}',
              style: TextStyle(
                color: ColorManager.white70,
                fontSize: ResponsiveManager.getResponsiveFontSize(16),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPrayerTimesList() {
    return Expanded(
      child: Column(
        children: [
          Text(
            'مواقيت الصلاة',
            style: TextStyle(
              color: ColorManager.white70,
              fontSize: ResponsiveManager.getResponsiveFontSize(18),
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: ResponsiveManager.safeBlockVertical),
          Expanded(
            child: ListView.builder(
              physics: const BouncingScrollPhysics(),
              itemCount: _prayerTimes.length,
              itemBuilder: (context, index) {
                final prayer = _prayerTimes[index];
                final isNext =
                    _nextPrayerInfo?.name.contains(prayer.name) ?? false;

                return _PrayerTimeCard(prayer: prayer, isNextPrayer: isNext);
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _PrayerTimeCard extends StatelessWidget {
  final PrayerTime prayer;
  final bool isNextPrayer;

  const _PrayerTimeCard({required this.prayer, required this.isNextPrayer});

  @override
  Widget build(BuildContext context) {
    ResponsiveManager.init(context);

    return Container(
      margin: EdgeInsets.symmetric(
        vertical: ResponsiveManager.safeBlockVertical * 0.5,
      ),
      decoration: BoxDecoration(
        color: isNextPrayer
            ? ColorManager.NavBarBack.withOpacity(0.9)
            : ColorManager.NavBarBack.withOpacity(0.6),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 6,
            offset: const Offset(0, 3),
          ),
        ],
        border: isNextPrayer
            ? Border.all(color: ColorManager.white70.withOpacity(0.5), width: 1)
            : null,
      ),
      child: ListTile(
        leading: Container(
          width: ResponsiveManager.getResponsiveFontSize(44),
          height: ResponsiveManager.getResponsiveFontSize(44),
          decoration: BoxDecoration(
            color: ColorManager.white70.withOpacity(isNextPrayer ? 0.3 : 0.2),
            shape: BoxShape.circle,
          ),
          child: Icon(
            _getPrayerIcon(prayer.englishName),
            color: ColorManager.white70,
            size: ResponsiveManager.getResponsiveFontSize(20),
          ),
        ),
        title: Row(
          children: [
            if (isNextPrayer)
              Icon(
                Icons.arrow_back,
                color: ColorManager.white70,
                size: ResponsiveManager.getResponsiveFontSize(16),
              ),
            SizedBox(width: ResponsiveManager.safeBlockHorizontal),
            Text(
              prayer.name,
              style: TextStyle(
                color: ColorManager.white70,
                fontSize: ResponsiveManager.getResponsiveFontSize(17),
                fontWeight: isNextPrayer ? FontWeight.bold : FontWeight.w600,
              ),
            ),
          ],
        ),
        trailing: Text(
          prayer.time,
          style: TextStyle(
            color: ColorManager.white70,
            fontSize: ResponsiveManager.getResponsiveFontSize(17),
            fontWeight: isNextPrayer ? FontWeight.bold : FontWeight.w600,
          ),
        ),
      ),
    );
  }

  IconData _getPrayerIcon(String englishName) {
    switch (englishName.toLowerCase()) {
      case 'fajr':
        return Icons.nightlight_round;
      case 'sunrise':
        return Icons.wb_sunny;
      case 'dhuhr':
        return Icons.brightness_5;
      case 'asr':
        return Icons.brightness_6;
      case 'maghrib':
        return Icons.nightlight_round;
      case 'isha':
        return Icons.nightlight;
      default:
        return Icons.access_time;
    }
  }
}
