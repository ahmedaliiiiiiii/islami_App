// ignore_for_file: avoid_print

import 'package:dio/dio.dart';

import 'Radio_model.dart';

class RadioService {
  final Dio _dio = Dio();

  Future<RadioModel?> getRadios() async {
    try {
      final response = await _dio.get(
        'https://mp3quran.net/api/v3/radios',
        options: Options(
          headers: {
            'Content-Type': 'application/json',
            'Accept': 'application/json',
          },
        ),
      );

      if (response.statusCode == 200) {
        return RadioModel.fromJson(response.data);
      } else {
        print('Failed to fetch radios: ${response.statusCode}');
        return null;
      }
    } catch (e) {
      print('Error fetching radios: $e');
      return null;
    }
  }
}

final radioService = RadioService();
