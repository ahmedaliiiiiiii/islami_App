// lib/APIs/prayer_times_service.dart
import 'package:dio/dio.dart';
import 'package:geolocator/geolocator.dart';

class PrayerTimesService {
  final Dio _dio = Dio();

  Future<Map<String, dynamic>> getPrayerTimes() async {
    try {
      // Get current location
      Position position = await _getCurrentLocation();

      // Get city name
      String cityName = await _getCityName(
        position.latitude,
        position.longitude,
      );

      // Fetch prayer times
      final response = await _dio.get(
        'http://api.aladhan.com/v1/timings/${_getTodayDate()}',
        queryParameters: {
          'latitude': position.latitude,
          'longitude': position.longitude,
          'method': 4, // Umm al-Qura method
          'school': 0, // Hanafi
        },
      );

      if (response.statusCode == 200) {
        Map<String, dynamic> data = response.data['data'];
        data['city'] = cityName;
        data['position'] = {
          'lat': position.latitude,
          'lng': position.longitude,
        };
        return data;
      } else {
        throw Exception('Failed to load prayer times');
      }
    } catch (e) {
      print('📍 Location error: $e - Using default location (Makkah)');
      return await _getDefaultPrayerTimes();
    }
  }

  Future<Position> _getCurrentLocation() async {
    // Check permissions
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      throw Exception('Location services are disabled');
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        throw Exception('Location permissions denied');
      }
    }

    if (permission == LocationPermission.deniedForever) {
      throw Exception('Location permissions permanently denied');
    }

    return await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.bestForNavigation,
    );
  }

  Future<String> _getCityName(double lat, double lng) async {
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
        String city = response.data['city'] ?? 'Unknown City';
        String country = response.data['countryName'] ?? 'Unknown Country';
        return '$city, $country';
      }
      return 'Your Location';
    } catch (e) {
      return 'Your Location';
    }
  }

  String _getTodayDate() {
    final now = DateTime.now();
    return '${now.day}-${now.month}-${now.year}';
  }

  Future<Map<String, dynamic>> _getDefaultPrayerTimes() async {
    // Default to Makkah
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
      data['city'] = 'Makkah, Saudi Arabia';
      return data;
    } else {
      throw Exception('Failed to load default prayer times');
    }
  }
}

final prayerTimesService = PrayerTimesService();
