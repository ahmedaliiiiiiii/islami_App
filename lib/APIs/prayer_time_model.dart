class PrayerTime {
  final String name;
  final String time;
  final String englishName;
  final String time24h;
  final bool isNextPrayer;

  PrayerTime({
    required this.name,
    required this.time,
    required this.englishName,
    required this.time24h,
    this.isNextPrayer = false,
  });

  @override
  String toString() {
    return 'PrayerTime{name: $name, time: $time, englishName: $englishName}';
  }
}

class PrayerTimesResponse {
  final Map<String, String> timings;
  final String date;
  final String hijriDate;
  final String city;

  PrayerTimesResponse({
    required this.timings,
    required this.date,
    required this.hijriDate,
    required this.city,
  });

  factory PrayerTimesResponse.fromJson(Map<String, dynamic> json, String city) {
    final timings = Map<String, String>.from(json['timings']);
    final date = json['date']['readable'] ?? '';
    final hijriDate = json['date']['hijri']['readable'] ?? '';

    return PrayerTimesResponse(
      timings: timings,
      date: date,
      hijriDate: hijriDate,
      city: city,
    );
  }
}

class NextPrayerInfo {
  final String name;
  final String remainingTime;
  final String exactTime;
  final bool isTomorrow;

  NextPrayerInfo({
    required this.name,
    required this.remainingTime,
    required this.exactTime,
    this.isTomorrow = false,
  });
}
