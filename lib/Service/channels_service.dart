import 'dart:convert';
import 'dart:io';
import 'package:easy_localization/easy_localization.dart';
import 'package:http/http.dart' as http;
import 'decryption_service.dart';

class ChannelsService {
  static const String secretKey = '7278508bca6b8f4bb40d6c606136afd9';

  static Future<List<Map<String, dynamic>>> loadChannels(int categoryId) async {
    String url = 'https://3in1.imokhles.com/api/v1/categories/$categoryId/channels';
    
    try {
      final response = await http
          .get(Uri.parse(url), headers: {'Content-Type': 'application/json'})
          .timeout(Duration(seconds: 10));

      if (response.statusCode == 200) {
        return _processResponse(response.body);
      } else {
        throw Exception('${'connection_error'.tr()}: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('${'connection_error'.tr()}: $e');
    }
  }

  static List<Map<String, dynamic>> _processResponse(String responseBody) {
    dynamic data = json.decode(responseBody);
    
    if (data is Map && data.containsKey('data')) {
      String encryptedData = data['data'];
      String decryptedData = DecryptionService.decryptResponse(encryptedData, secretKey);
      dynamic finalData = json.decode(decryptedData);
      
      return _extractChannelsFromData(finalData);
    } else {
      throw Exception('unexpected_structure'.tr());
    }
  }

  static List<Map<String, dynamic>> _extractChannelsFromData(dynamic data) {
    List<dynamic> channels = [];

    if (data is List) {
      channels = data;
    } else if (data is Map) {
      if (data.containsKey('data') && data['data'] is List) {
        channels = data['data'];
      } else if (data.containsKey('channels') && data['channels'] is List) {
        channels = data['channels'];
      } else {
        channels = [data];
      }
    }

    return channels.map<Map<String, dynamic>>((channel) {
      return {
        "name": channel['name']?.toString() ?? 'بدون اسم',
        "logo": channel['logo']?.toString() ?? '',
        "links": (channel['links'] != null && channel['links'].isNotEmpty)
            ? List<Map<String, dynamic>>.from(channel['links'])
            : [],
      };
    }).toList();
  }

  static List<Map<String, dynamic>> getSampleData() {
    return [
      {
        'name': 'beIN SPORTS 1',
        'logo': 'https://example.com/logo1.png',
        'links': [
          {'resolution': 'HD', 'link': 'http://example.com/stream1'},
          {'resolution': 'SD', 'link': 'http://example.com/stream1_sd'},
        ],
      },
      {
        'name': 'beIN SPORTS 2',
        'logo': 'https://example.com/logo2.png',
        'links': [
          {'resolution': 'HD', 'link': 'http://example.com/stream2'},
          {'resolution': 'SD', 'link': 'http://example.com/stream2_sd'},
        ],
      },
      {
        'name': 'beIN SPORTS 3',
        'logo': 'https://example.com/logo3.png',
        'links': [
          {'resolution': 'FHD', 'link': 'http://example.com/stream3'},
          {'resolution': 'HD', 'link': 'http://example.com/stream3_hd'},
        ],
      },
      {
        'name': 'Al Kass Sports',
        'logo': 'https://example.com/logo4.png',
        'links': [
          {'resolution': 'SD', 'link': 'http://example.com/stream4'},
        ],
      },
    ];
  }

  // إحنا هنا مش محتاجين getBestLink بعد دلوقتي
}
