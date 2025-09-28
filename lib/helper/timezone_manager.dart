import 'package:intl/intl.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz;

class TimezoneManager {
  void initializeTimeZones() {
    tz.initializeTimeZones();
  }

  String getTimeZoneFromCoordinates(double latitude, double longitude) {
    try {
      // منطقة الشرق الأوسط وشمال أفريقيا
      if (latitude >= 12 && latitude <= 40 && longitude >= 25 && longitude <= 60) {
        return 'Asia/Riyadh';
      }

      // أوروبا الغربية
      if (latitude >= 35 && latitude <= 60 && longitude >= -10 && longitude <= 20) {
        return 'Europe/London';
      }

      // أوروبا الشرقية
      if (latitude >= 40 && latitude <= 60 && longitude >= 20 && longitude <= 40) {
        return 'Europe/Istanbul';
      }

      // أمريكا الشمالية - الشرق
      if (latitude >= 25 && latitude <= 50 && longitude >= -90 && longitude <= -60) {
        return 'America/New_York';
      }

      // أمريكا الشمالية - الغرب
      if (latitude >= 30 && latitude <= 50 && longitude >= -125 && longitude <= -110) {
        return 'America/Los_Angeles';
      }

      // آسيا الشرقية
      if (latitude >= 20 && latitude <= 50 && longitude >= 100 && longitude <= 150) {
        return 'Asia/Tokyo';
      }

      return tz.local.name;
    } catch (e) {
      return 'Africa/Cairo';
    }
  }

  String convertToUserTime(String dateTimeStr, String userTimeZone, String languageCode) {
    try {
      DateTime originalTime = DateTime.parse(dateTimeStr);
      final userLocation = tz.getLocation(userTimeZone);
      final userTime = tz.TZDateTime.from(originalTime, userLocation);

      if (languageCode == 'ar') {
        String formattedTime = DateFormat('h:mm').format(userTime);
        String period = userTime.hour < 12 ? 'ص' : 'م';
        return '$formattedTime $period';
      } else {
        return DateFormat('HH:mm').format(userTime);
      }
    } catch (e) {
      return '--:--';
    }
  }
}