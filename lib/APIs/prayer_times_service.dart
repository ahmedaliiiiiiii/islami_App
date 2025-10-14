// ignore_for_file: avoid_print

import 'package:dio/dio.dart';
import 'package:geolocator/geolocator.dart';

class PrayerTimesService {
  final Dio _dio = Dio();

  Future<Map<String, dynamic>> getPrayerTimes() async {
    try {
      // الحصول على الموقع الحالي
      Position position = await _getCurrentLocation();

      // الحصول على اسم المدينة
      String cityName = await getCityName(
        position.latitude,
        position.longitude,
      );

      final response = await _dio.get(
        'http://api.aladhan.com/v1/timings/${_getTodayDate()}',
        queryParameters: {
          'latitude': position.latitude,
          'longitude': position.longitude,
          'method': 4, // طريقة حساب جامعة أم القرى
          'school': 0, // المذهب الحنفي
        },
      );

      if (response.statusCode == 200) {
        Map<String, dynamic> data = response.data['data'];
        data['city'] = cityName; // إضافة اسم المدينة للبيانات
        data['position'] = position; // إضافة الإحداثيات
        return data;
      } else {
        throw Exception('Failed to load prayer times');
      }
    } catch (e) {
      // إذا فشل الحصول على الموقع، استخدام بيانات افتراضية لمكة
      print('Error getting location: $e');
      return await _getDefaultPrayerTimes();
    }
  }

  Future<Position> _getCurrentLocation() async {
    bool serviceEnabled;
    LocationPermission permission;

    // تحقق إذا كانت خدمة الموقع مفعلة
    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      throw Exception('خدمة الموقع غير مفعلة');
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        throw Exception('تم رفض أذونات الموقع');
      }
    }

    if (permission == LocationPermission.deniedForever) {
      throw Exception('أذونات الموقع مرفوضة بشكل دائم');
    }

    return await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.best,
    );
  }

  // دالة محسنة للحصول على اسم المدينة
  Future<String> getCityName(double lat, double lng) async {
    try {
      final response = await _dio.get(
        'https://api.bigdatacloud.net/data/reverse-geocode-client',
        queryParameters: {
          'latitude': lat,
          'longitude': lng,
          'localityLanguage': 'ar',
        },
      );

      if (response.statusCode == 200) {
        String city = response.data['city'] ?? '';
        String country = response.data['countryName'] ?? '';

        if (city.isNotEmpty && country.isNotEmpty) {
          return '$city, $country';
        } else if (city.isNotEmpty) {
          return city;
        } else {
          return 'موقعك الحالي';
        }
      }
      return 'موقعك الحالي';
    } catch (e) {
      return 'موقعك الحالي';
    }
  }

  String _getTodayDate() {
    final now = DateTime.now();
    return '${now.day}-${now.month}-${now.year}';
  }

  Future<Map<String, dynamic>> _getDefaultPrayerTimes() async {
    // بيانات افتراضية لمكة المكرمة
    final response = await _dio.get(
      'http://api.aladhan.com/v1/timings/${_getTodayDate()}',
      queryParameters: {
        'latitude': 21.4225,
        'longitude': 39.8262,
        'method': 4,
        'school': 0,
      },
    );

    if (response.statusCode == 200) {
      Map<String, dynamic> data = response.data['data'];
      data['city'] = 'مكة المكرمة, السعودية';
      return data;
    } else {
      throw Exception('Failed to load default prayer times');
    }
  }
}

final prayerTimesService = PrayerTimesService();
