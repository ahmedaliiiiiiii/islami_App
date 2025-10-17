// ignore_for_file: avoid_print, file_names, prefer_interpolation_to_compose_strings, unused_import, unused_element

import 'dart:convert';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';

import 'Radios.dart';

class RadioService {
  static final RadioService _instance = RadioService._internal();
  factory RadioService() => _instance;
  RadioService._internal() {
    _initializeDio();
  }

  late Dio _dio;
  List<Radios>? _cachedRadios;
  DateTime? _lastFetchTime;
  final Connectivity _connectivity = Connectivity();

  /// تهيئة Dio بإعدادات متقدمة
  void _initializeDio() {
    _dio = Dio(
      BaseOptions(
        baseUrl: 'https://mp3quran.net/api/v3/',
        connectTimeout: const Duration(seconds: 8),
        receiveTimeout: const Duration(seconds: 8),
        sendTimeout: const Duration(seconds: 8),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'User-Agent': 'IslamiApp/1.0.0',
        },
      ),
    );

    // إضافة interceptors للتحكم في الطلبات
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          print('🌐 طلب API: ${options.uri}');

          // التحقق من الاتصال بالإنترنت
          final connectivityResult = await _connectivity.checkConnectivity();
          if (connectivityResult == ConnectivityResult.none) {
            return handler.reject(
              DioException(
                requestOptions: options,
                error: 'no_internet',
                type: DioExceptionType.connectionError,
              ),
            );
          }

          return handler.next(options);
        },
        onResponse: (response, handler) {
          print('✅ استجابة ناجحة: ${response.statusCode}');
          return handler.next(response);
        },
        onError: (error, handler) {
          print('❌ خطأ في API: ${error.message}');
          return handler.next(error);
        },
      ),
    );
  }

  /// جلب محطات الراديو مع التخزين المؤقت المحسن
  Future<List<Radios>> getRadios({bool forceRefresh = false}) async {
    // استخدام البيانات المخزنة إذا كانت حديثة
    if (!forceRefresh &&
        _cachedRadios != null &&
        _lastFetchTime != null &&
        DateTime.now().difference(_lastFetchTime!).inMinutes < 15) {
      print('💾 استخدام البيانات المخزنة - ${_cachedRadios!.length} محطة');
      return _cachedRadios!;
    }

    try {
      print('🔄 جلب محطات جديدة من API...');

      final response = await _dio.get(
        'radios',
        options: Options(
          responseType: ResponseType.json,
          receiveTimeout: const Duration(seconds: 10),
        ),
      );

      print('✅ استجابة API: ${response.statusCode}');

      if (response.statusCode == 200) {
        final data = response.data;

        // طباعة جزء من البيانات للتdebug
        final dataString = data.toString();
        print(
          '📦 بيانات API (الجزء الأول): ${dataString.length > 200 ? dataString.substring(0, 200) + '...' : dataString}',
        );

        if (data is Map<String, dynamic> && data['radios'] is List) {
          final radiosList = data['radios'] as List;
          print('🔢 عدد المحطات في API: ${radiosList.length}');

          // طباعة أول 3 محطات للتdebug
          if (radiosList.isNotEmpty) {
            final limit = radiosList.length < 3 ? radiosList.length : 3;
            for (int i = 0; i < limit; i++) {
              final item = radiosList[i];
              if (item is Map<String, dynamic>) {
                print(
                  '📻 مثال محطة ${i + 1}: ${item['name']} - ${item['url']}',
                );
              }
            }
          }

          final radios = await _processRadiosData(radiosList);

          // تخزين البيانات مؤقتاً
          _cachedRadios = radios;
          _lastFetchTime = DateTime.now();

          print('🎯 تم تحميل ${radios.length} محطة بنجاح');
          return radios;
        } else {
          print('❌ تنسيق بيانات غير متوقع');
          print('📊 نوع البيانات: ${data.runtimeType}');
          if (data is Map<String, dynamic>) {
            print('🔑 مفاتيح البيانات: ${data.keys.join(', ')}');
          }
          throw Exception('تنسيق بيانات غير صالح');
        }
      } else {
        print('❌ فشل الاتصال بالخادم: ${response.statusCode}');
        print('📄 تفاصيل الخطأ: ${response.statusMessage}');
        throw Exception('فشل الاتصال بالخادم: ${response.statusCode}');
      }
    } on DioException catch (error) {
      print('❌ فشل جلب المحطات (DioError): $error');
      print('🌐 نوع الخطأ: ${error.type}');
      print('📡 رسالة الخطأ: ${error.message}');

      if (error.response != null) {
        print('📊 بيانات استجابة الخطأ: ${error.response?.data}');
      }

      // استخدام المحطات الافتراضية في حالة الخطأ
      if (_cachedRadios != null && _cachedRadios!.isNotEmpty) {
        print(
          '🔄 استخدام البيانات المخزنة بسبب الخطأ - ${_cachedRadios!.length} محطة',
        );
        return _cachedRadios!;
      }

      print('🔄 استخدام المحطات الافتراضية بسبب الخطأ');
      return _getDefaultRadios();
    } catch (error) {
      print('❌ خطأ غير متوقع في getRadios: $error');
      print('📝 نوع الخطأ: ${error.runtimeType}');

      // استخدام المحطات الافتراضية في حالة الخطأ
      if (_cachedRadios != null && _cachedRadios!.isNotEmpty) {
        print('🔄 استخدام البيانات المخزنة بسبب الخطأ غير المتوقع');
        return _cachedRadios!;
      }

      print('🔄 استخدام المحطات الافتراضية بسبب الخطأ غير المتوقع');
      return _getDefaultRadios();
    }
  }

  /// معالجة بيانات المحطات مع تحسين الأداء
  Future<List<Radios>> _processRadiosData(List<dynamic> radiosList) async {
    final List<Radios> radios = [];

    print('📊 معالجة ${radiosList.length} محطة من API');

    for (int i = 0; i < radiosList.length; i++) {
      try {
        final item = radiosList[i];

        if (item is Map<String, dynamic>) {
          final radio = Radios.fromJson(item);

          // طباعة معلومات المحطة للتdebug
          print('📻 المحطة ${i + 1}: ${radio.name} - ${radio.url}');

          // قبول جميع المحطات مؤقتاً للتجربة
          if (radio.url != null && radio.url!.isNotEmpty) {
            radios.add(radio);
            print('✅ تمت إضافة المحطة: ${radio.name}');
          } else {
            print('❌ تخطي محطة بدون رابط: ${radio.name}');
          }
        } else {
          print('⚠️ تخطي عنصر غير صالح: $item');
        }
      } catch (e) {
        print('❌ خطأ في معالجة المحطة $i: $e');
      }
    }

    print('🎯 إجمالي المحطات المضافة: ${radios.length}');
    return radios;
  }

  // إضافة هذه الدالة في radio_services.dart
  // List<Radios> _getDefaultRadios() {
  //   return [
  //     Radios(
  //       id: 101,
  //       name: "📻 القرآن الكريم - MBC",
  //       url: "https://mbcquran.ice.infomaniak.ch/mbcquran.aac",
  //     ),
  //     Radios(
  //       id: 102,
  //       name: "📻 إذاعة القرآن الكريم مصر",
  //       url: "https://radio.maspero.eg/radio/8000/radio.mp3",
  //     ),
  //     Radios(
  //       id: 103,
  //       name: "📻 راديو القرآن الكريم",
  //       url: "https://stream-158.zeno.fm/0v7a2tyh8hquv",
  //     ),
  //     Radios(
  //       id: 104,
  //       name: "📻 القرآن الكريم - قناة المجد",
  //       url: "https://stream.zeno.fm/0v7a2tyh8hquv",
  //     ),
  //   ];
  // }
  /// التحقق من جودة المحطة مع معايير محسنة
  bool _isValidRadioUrl(String url) {
    if (url.isEmpty) {
      return false;
    }

    final urlLower = url.toLowerCase();

    // استبعاد الروابط التالفة أو غير المدعومة
    if (urlLower.contains('test') ||
        urlLower.contains('localhost') ||
        urlLower.length < 10 ||
        urlLower.contains('undefined')) {
      return false;
    }

    // قبول أنواع الصيغ المدعومة فقط
    final supportedFormats = ['.mp3', '.aac', '.m3u8', '.pls'];
    final hasSupportedFormat = supportedFormats.any(
      (format) => urlLower.contains(format),
    );

    return urlLower.startsWith('http') && hasSupportedFormat;
  }

  /// تقييم جودة المحطة مع معايير محسنة
  int _getRadioQuality(Radios radio) {
    int score = 0;
    final url = radio.url?.toLowerCase() ?? '';
    final name = radio.name?.toLowerCase() ?? '';

    if (url.contains('.aac')) score += 3; // AAC أعلى جودة
    if (url.contains('https')) score += 2; // HTTPS أكثر أماناً
    if (url.contains('mp3quran') || name.contains('قرآن')) score += 3;
    if (url.contains('quran')) score += 2; // محطات قرآنية مفضلة
    if (url.contains('radio')) score += 1; // كلمة radio مؤشر جيد

    // استبعاد المحطات ذات الأسماء غير الواضحة
    if (name.contains('test') || name.contains('unknown')) score -= 5;

    return score;
  }

  /// محطات افتراضية عالية الجودة ومضمونة
  List<Radios> _getDefaultRadios() {
    print('🔄 استخدام المحطات الافتراضية عالية الجودة');

    return [
      Radios(
        id: 101,
        name: "📻 القرآن الكريم - جودة عالية",
        url: "https://qurantv.azurewebsites.net/riyadh",
      ),
      Radios(
        id: 102,
        name: "📻 MBC قرآن - مباشر",
        url: "https://mbcquran.ice.infomaniak.ch/mbcquran.aac",
      ),
      Radios(
        id: 103,
        name: "📻 إذاعة القرآن الكريم مصر",
        url: "https://radio.maspero.eg/radio/8000/radio.mp3",
      ),
      Radios(
        id: 104,
        name: "📻 راديو الإسلام - وضوح",
        url: "https://stream-158.zeno.fm/0v7a2tyh8hquv",
      ),
    ];
  }

  /// إعادة تحميل المحطات
  Future<List<Radios>> refreshRadios() async {
    return await getRadios(forceRefresh: true);
  }

  /// تنظيف الذاكرة المؤقتة
  void clearCache() {
    _cachedRadios = null;
    _lastFetchTime = null;
    print('🗑️ تم تنظيف الذاكرة المؤقتة للمحطات');
  }
}

// Instance عالمية
final radioService = RadioService();
