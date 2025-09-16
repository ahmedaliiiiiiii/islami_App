// radio_service.dart
// ignore_for_file: avoid_print

import 'package:dio/dio.dart';

import 'Radio_model.dart';
import 'Radios.dart';
import 'api_manager.dart';

class RadioService {
  final ApiManager _apiManager = ApiManager();

  Future<RadioModel?> getRadios() async {
    try {
      final response = await _apiManager.get('radios');

      if (response.statusCode == 200) {
        return RadioModel.fromJson(response.data);
      } else {
        print('Failed to fetch radios: ${response.statusCode}');
        return null;
      }
    } on DioException catch (e) {
      print('Dio error fetching radios: ${e.message}');
      return null;
    } catch (e) {
      print('Unexpected error fetching radios: $e');
      return null;
    }
  }

  Future<List<Radios>?> searchRadios(String query) async {
    try {
      final response = await _apiManager.get(
        'search',
        queryParameters: {'query': query, 'type': 'recitation'},
      );

      if (response.statusCode == 200) {
        // Assuming the search endpoint returns the same structure
        final radioModel = RadioModel.fromJson(response.data);
        return radioModel.radios;
      } else {
        print('Failed to search radios: ${response.statusCode}');
        return null;
      }
    } on DioException catch (e) {
      print('Dio error searching radios: ${e.message}');
      return null;
    } catch (e) {
      print('Unexpected error searching radios: $e');
      return null;
    }
  }
}

// Singleton instance
final radioService = RadioService();
