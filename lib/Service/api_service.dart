// // services/api_service.dart
// import 'dart:convert';
// import 'package:http/http.dart' as http;
// import 'decryption_service.dart';
// import '../model/channel_model.dart';

// class ApiService {
//   static Future<List<Channel>> getChannels() async {
//     final response = await http.get(
//       Uri.parse('${DecryptionService.baseUrl}api/v1/channels'),
//     );

//     if (response.statusCode == 200) {
//       try {
//         String decryptedData = DecryptionService.decryptResponse(
//           response.body,
//           DecryptionService.secretKey,
//         );

//         Map<String, dynamic> decodedData = json.decode(decryptedData);

//         // افترضنا أن البيانات تأتي ضمن List في key باسم 'data'
//         List channelsList = decodedData['data'] ?? [];

//         return channelsList.map((json) => Channel.fromJson(json)).toList();
//       } catch (e) {
//         throw Exception('فشل في تحويل البيانات: $e');
//       }
//     } else {
//       throw Exception('فشل في تحميل البيانات من السيرفر');
//     }
//   }

//   // يمكنك إضافة دوال أخرى للحصول على التصنيفات هنا
//   // static Future<List<Category>> getCategories() async {...}
// }
