import 'dart:convert';

class DecryptionService {
  static String decryptResponse(String encryptedInput, String key) {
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
}