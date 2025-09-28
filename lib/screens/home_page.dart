import 'dart:async';
import 'dart:convert';
import 'dart:isolate';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:cached_network_image/cached_network_image.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:liveee/screens/chennels.dart';

// صفحة عرض التصنيفات
class CategoriesPage extends StatefulWidget {
  const CategoriesPage({super.key});

  @override
  _CategoriesPageState createState() => _CategoriesPageState();
}

class _CategoriesPageState extends State<CategoriesPage> {
  // قائمة التصنيفات
  List<dynamic> categories = [];
  // حالة التحميل
  bool isLoading = false;
  // رسالة خطأ في حال الفشل
  String errorMessage = '';
  // رابط API الحالي
  String currentUrl = '';

  // المفتاح السري لفك التشفير
  static const String secretKey = '7278508bca6b8f4bb40d6c606136afd9';

  // قائمة روابط API المحتملة
  static const List<Map<String, String>> apiEndpoints = [
    {'base': 'https://3in1.imokhles.com', 'path': '/api/v1/categories'},
  ];

  // متغيرات لتخزين قيم MediaQuery
  late double screenWidth;
  late bool isPortrait;
  late double appBarHeight;

  // ValueNotifier لإدارة حالة التحميل لتجنب إعادة بناء كامل الواجهة
  final ValueNotifier<bool> _isLoadingNotifier = ValueNotifier<bool>(false);
  final ValueNotifier<String> _errorMessageNotifier = ValueNotifier<String>('');

  // SharedPreferences instance
  late SharedPreferences _prefs;

  @override
  void initState() {
    super.initState();
    _initSharedPreferences();
  }

  // تهيئة SharedPreferences
  Future<void> _initSharedPreferences() async {
    _prefs = await SharedPreferences.getInstance();
    // محاولة تحميل الرابط الناجح من الذاكرة المؤقتة
    final savedUrl = _prefs.getString('last_successful_url');
    if (savedUrl != null && savedUrl.isNotEmpty) {
      _loadFromSavedUrl(savedUrl);
    } else {
      // بدء اختبار جميع الروابط عند فتح الصفحة
      _testAllEndpoints();
    }
  }

  // تحميل البيانات من الرابط المحفوظ
  Future<void> _loadFromSavedUrl(String url) async {
    _isLoadingNotifier.value = true;
    _errorMessageNotifier.value = '';

    try {
      final response = await http
          .get(Uri.parse(url), headers: {'Content-Type': 'application/json'})
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        currentUrl = url;
        // استخدام isolate لمعالجة البيانات الثقيلة
        await _processResponseInIsolate(response.body);
      } else {
        // إذا فشل الرابط المحفوظ، جرب جميع الروابط
        _testAllEndpoints();
      }
    } catch (e) {
      // إذا فشل الرابط المحفوظ، جرب جميع الروابط
      _testAllEndpoints();
    }
  }

  // تجربة جميع روابط الـ API حتى نجد رابط صحيح
  Future<void> _testAllEndpoints() async {
    if (!mounted) return;

    _isLoadingNotifier.value = true;
    _errorMessageNotifier.value = '';

    for (var endpoint in apiEndpoints) {
      if (!mounted) return;

      String url = '${endpoint['base']}${endpoint['path']}';

      try {
        final response = await http
            .get(Uri.parse(url), headers: {'Content-Type': 'application/json'})
            .timeout(const Duration(seconds: 10));

        if (response.statusCode == 200) {
          if (!mounted) return;

          currentUrl = url;
          // حفظ الرابط الناجح في SharedPreferences
          _prefs.setString('last_successful_url', url);
          // استخدام isolate لمعالجة البيانات الثقيلة
          await _processResponseInIsolate(response.body);
          return; // توقف عند أول رابط ناجح
        }
      } catch (e) {
        continue; // جرب الرابط اللي بعده لو فيه خطأ
      }
    }

    // لو كل الروابط فشلت
    if (!mounted) return;
    _errorMessageNotifier.value = 'connection_error'.tr();
    _isLoadingNotifier.value = false;
  }

  // معالجة الاستجابة في isolate منفصل
  Future<void> _processResponseInIsolate(String responseBody) async {
    try {
      final processedData = await compute(_processResponseIsolate, {
        'responseBody': responseBody,
        'secretKey': secretKey,
      });

      if (!mounted) return;

      if (processedData['error'] != null) {
        _errorMessageNotifier.value = processedData['error'];
        _isLoadingNotifier.value = false;
      } else {
        setState(() {
          categories = processedData['categories'];
        });
        _isLoadingNotifier.value = false;
        _errorMessageNotifier.value = categories.isEmpty
            ? 'no_categories_available'.tr()
            : '';
      }
    } catch (e) {
      if (!mounted) return;
      _errorMessageNotifier.value =
          '${'data_processing_error'.tr()}: ${e.toString()}';
      _isLoadingNotifier.value = false;
    }
  }

  // دالة معالجة الاستجابة في isolate (يجب أن تكون static)
  static Map<String, dynamic> _processResponseIsolate(
    Map<String, dynamic> data,
  ) {
    final String responseBody = data['responseBody'];
    final String secretKey = data['secretKey'];

    try {
      // تحويل البيانات من JSON
      dynamic jsonData = json.decode(responseBody);

      // التأكد أن الاستجابة تحتوي على مفتاح data
      if (jsonData is Map && jsonData.containsKey('data')) {
        String encryptedData = jsonData['data'];

        try {
          // فك تشفير البيانات
          String decryptedData = _decryptResponse(encryptedData, secretKey);

          // تحليل البيانات بعد فك التشفير
          dynamic finalData = json.decode(decryptedData);

          return _handleDecryptedDataIsolate(finalData);
        } catch (decryptError) {
          return {'error': '${'decryption_failed'.tr()}: $decryptError'};
        }
      } else {
        return {'error': 'unexpected_structure'.tr()};
      }
    } catch (e) {
      return {'error': '${'data_processing_error'.tr()}: ${e.toString()}'};
    }
  }

  // التعامل مع البيانات بعد فك التشفير وتحويلها لقائمة تصنيفات في isolate
  static Map<String, dynamic> _handleDecryptedDataIsolate(dynamic data) {
    List<dynamic> categoriesList = [];

    if (data is List) {
      // لو البيانات عبارة عن List مباشرة
      categoriesList = data;
    } else if (data is Map) {
      // لو البيانات Map فيها مفتاح data أو categories
      if (data.containsKey('data') && data['data'] is List) {
        categoriesList = data['data'];
      } else if (data.containsKey('categories') && data['categories'] is List) {
        categoriesList = data['categories'];
      } else {
        // لو البيانات Map من غير قوائم، نضيفها كعنصر واحد
        categoriesList = [data];
      }
    }

    return {'categories': categoriesList};
  }

  // فك تشفير البيانات القادمة من السيرفر
  static String _decryptResponse(String encryptedInput, String key) {
    try {
      int keyLength = key.length;
      StringBuffer decryptedBuffer = StringBuffer();

      int i = 0;
      while (i < encryptedInput.length - 1) {
        String hexPair = encryptedInput.substring(i, i + 2);
        int encryptedByte = int.parse(hexPair, radix: 16);
        int keyIndex = (i ~/ 2) % keyLength;
        int keyCharCode = key.codeUnitAt(keyIndex);
        int decryptedByte = encryptedByte ^ keyCharCode;
        decryptedBuffer.write(String.fromCharCode(decryptedByte));
        i += 2;
      }

      String base64String = decryptedBuffer.toString();
      List<int> decodedBytes = base64.decode(base64String);
      return utf8.decode(decodedBytes);
    } catch (e) {
      throw Exception('فشل في فك التشفير: $e');
    }
  }

  // فتح صفحة القنوات الخاصة بالتصنيف
  void _openCategoryChannels(Map<String, dynamic> category) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ChannelsPage(
          categoryId: category['id'],
          categoryName: category['name'],
        ),
      ),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // تخزين قيم MediaQuery لتجنب إعادة حسابها في كل build
    screenWidth = MediaQuery.of(context).size.width;
    isPortrait = MediaQuery.of(context).orientation == Orientation.portrait;
    appBarHeight = isPortrait
        ? screenWidth *
              0.33 // 33% من العرض في الوضع العمودي
        : screenWidth * 0.15; // 15% من العرض في الوضع الأفقي
  }

  @override
  void dispose() {
    _isLoadingNotifier.dispose();
    _errorMessageNotifier.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromRGBO(11, 58, 85, 0.473),
      body: Column(
        children: [
          Expanded(
            child: ValueListenableBuilder<bool>(
              valueListenable: _isLoadingNotifier,
              builder: (context, isLoading, _) {
                return ValueListenableBuilder<String>(
                  valueListenable: _errorMessageNotifier,
                  builder: (context, errorMessage, __) {
                    if (isLoading) {
                      return _buildLoadingState();
                    } else if (errorMessage.isNotEmpty) {
                      return _buildErrorState(errorMessage);
                    } else if (categories.isEmpty) {
                      return _buildEmptyState();
                    } else {
                      return _buildCategoriesGrid();
                    }
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // حالة التحميل
  Widget _buildLoadingState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
          ),
          const SizedBox(height: 16),
          Text(
            'loading'.tr(),
            style: const TextStyle(fontFamily: 'RH-ZAK', color: Colors.white),
          ),
        ],
      ),
    );
  }

  // حالة وجود خطأ
  Widget _buildErrorState(String errorMessage) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.wifi_off, size: 64, color: Colors.orange),
            const SizedBox(height: 20),
            Text(
              errorMessage,
              style: const TextStyle(
                fontFamily: 'RH-ZAK',
                color: Colors.white,
                fontSize: 16,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: _testAllEndpoints,
              icon: const Icon(Icons.refresh),
              label: Text(
                'try_again'.tr(),
                style: const TextStyle(fontFamily: 'RH-ZAK'),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // حالة عدم وجود تصنيفات
  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.search_off, size: 64, color: Colors.white54),
          const SizedBox(height: 16),
          Text(
            'no_categories_available'.tr(),
            style: const TextStyle(
              fontFamily: 'RH-ZAK',
              color: Colors.white54,
              fontSize: 18,
            ),
          ),
        ],
      ),
    );
  }

  // عرض شبكة التصنيفات
  Widget _buildCategoriesGrid() {
    return GridView.builder(
      padding: const EdgeInsets.only(top: 15, left: 11, right: 11, bottom: 11),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3, // 3 تصنيفات في الصف
        crossAxisSpacing: 10,
        mainAxisSpacing: 16,
        childAspectRatio: 0.68,
      ),
      itemCount: categories.length,
      itemBuilder: (context, index) {
        final category = categories[index];
        return _buildCategoryCard(category, screenWidth / 3 - 20);
      },
    );
  }

  // عنصر كارت التصنيف
  Widget _buildCategoryCard(Map<String, dynamic> category, double cardWidth) {
    String categoryName = category['name'] ?? 'تصنيف غير معروف';
    String categoryLogo = category['logo'] ?? '';

    return Container(
      decoration: BoxDecoration(
        color: const Color.fromRGBO(2, 31, 48, 1),
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: Colors.white, width: 0.9),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.4),
            blurRadius: 8, // تقليل Blur لتقليل الحمل على الـ GPU
            offset: const Offset(0, 4), // تقليل الإزاحة
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () => _openCategoryChannels(category),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 16),
              // دائرة عرض شعار التصنيف (استبدلنا ClipOval بـ ClipRRect لتقليل الحمل)
              SizedBox(
                width: cardWidth * 0.8,
                height: cardWidth * 0.8,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(cardWidth * 0.4),
                  child: Container(
                    color: const Color.fromRGBO(31, 54, 68, 1),
                    child:
                        categoryLogo.isNotEmpty &&
                            categoryLogo.startsWith('http')
                        ? CachedNetworkImage(
                            imageUrl: categoryLogo,
                            fit: BoxFit.cover,
                            placeholder: (context, url) => const Center(
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  Colors.white,
                                ),
                              ),
                            ),
                            errorWidget: (context, url, error) => Center(
                              child: Icon(
                                Icons.category,
                                size: cardWidth * 0.3,
                                color: Colors.white54,
                              ),
                            ),
                            memCacheWidth:
                                (cardWidth *
                                        0.8 *
                                        WidgetsBinding
                                            .instance
                                            .window
                                            .devicePixelRatio)
                                    .round(),
                            maxWidthDiskCache:
                                (cardWidth *
                                        0.8 *
                                        WidgetsBinding
                                            .instance
                                            .window
                                            .devicePixelRatio)
                                    .round(),
                          )
                        : Center(
                            child: Icon(
                              Icons.category,
                              size: cardWidth * 0.3,
                              color: Colors.white54,
                            ),
                          ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              // اسم التصنيف
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: SizedBox(
                  width: double.infinity,
                  child: Text(
                    categoryName,
                    style: TextStyle(
                      fontFamily: 'RH-ZAK',
                      color: Colors.white,
                      fontSize: cardWidth * 0.12,
                      fontWeight: FontWeight.w600,
                      height: 1.5,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
