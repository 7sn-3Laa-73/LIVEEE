import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:intl/intl.dart';

class MatchCard extends StatelessWidget {
  static const String STATUS_SOON = 'soon';
  static const String STATUS_LIVE = 'live';
  static const String STATUS_NOT_STARTED = 'not_started';
  static const String STATUS_ENDED = 'ended';

  final Map<String, dynamic> match;
  final String userTimeZone;
  final String languageCode;
  final Function(
    String videoUrl,
    String channelName,
    List<dynamic> qualityLinks,
  )
  onTap;
  final Function(String, String) convertToUserTime;
  final Function(Map<String, dynamic>) determineMatchStatus;

  const MatchCard({
    Key? key,
    required this.match,
    required this.userTimeZone,
    required this.languageCode,
    required this.onTap,
    required this.convertToUserTime,
    required this.determineMatchStatus,
  }) : super(key: key);

  String? _getFHDLink(List<dynamic> links) {
    for (var link in links) {
      if (link is Map &&
          link['label']?.toString().toUpperCase() == 'FHD' &&
          link['link'] != null &&
          link['link'] != '#') {
        return link['link'];
      }
    }

    for (var link in links) {
      if (link is Map && link['link'] != null && link['link'] != '#') {
        return link['link'];
      }
    }

    return null;
  }

  // دالة للحصول على النص المترجم للحالة
  String _getTranslatedStatus(String status) {
    switch (status) {
      case STATUS_SOON:
        return 'soon'.tr();
      case STATUS_LIVE:
        return 'live'.tr();
      case STATUS_NOT_STARTED:
        return 'not_started'.tr();
      case STATUS_ENDED:
        return 'ended'.tr();
      default:
        return status;
    }
  }

  // دالة للحصول على لون النص للحالة (بدون خلفية)
  Color _getStatusTextColor(String status) {
    if (status == STATUS_LIVE) {
      return Color.fromRGBO(189, 255, 37, 1); // فوسفوري
    } else if (status == STATUS_ENDED) {
      return Colors.red;
    } else if (status == STATUS_SOON) {
      return Colors.orange;
    } else {
      return Colors.white;
    }
  }

  // دالة لتحويل الوقت إلى تنسيق 12 ساعة
  String _formatTo12Hour(String timeString) {
    try {
      // افتراض أن timeString بتنسيق "HH:mm"
      List<String> parts = timeString.split(':');
      if (parts.length >= 2) {
        int hour = int.parse(parts[0]);
        int minute = int.parse(parts[1]);

        String period = hour >= 12 ? 'PM' : 'AM';
        int hour12 = hour % 12;
        if (hour12 == 0) hour12 = 12;

        return '${hour12.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')} $period';
      }
      return timeString;
    } catch (e) {
      return timeString;
    }
  }

  @override
  Widget build(BuildContext context) {
    String homeTeam = match['Team-Left']?['Name'] ?? 'unknown'.tr();
    String awayTeam = match['Team-Right']?['Name'] ?? 'unknown'.tr();
    String league = match['Cup-Name'] ?? 'unknown'.tr();
    String statusKey = determineMatchStatus(match);
    String status = _getTranslatedStatus(statusKey);
    String channel = match['Tv'] ?? 'unknown'.tr();
    String commentator = match['Mic'] ?? 'unknown'.tr();
    String homeScore = match['Team-Left']?['Goal']?.toString() ?? '0';
    String awayScore = match['Team-Right']?['Goal']?.toString() ?? '0';
    String homeLogo = match['Team-Left']?['Logo'] ?? '';
    String awayLogo = match['Team-Right']?['Logo'] ?? '';
    String cupLogo = match['Cup-Logo'] ?? '';
    String startTime = match['Time-Start'] ?? '';
    String timeZone = match['Time-Zone'] ?? '+00:00';

    String userTime = convertToUserTime(startTime, timeZone);
    // تحويل الوقت إلى تنسيق 12 ساعة
    userTime = _formatTo12Hour(userTime);

    List<dynamic> links = match['links'] ?? [];
    String? videoUrl = _getFHDLink(links);

    return GestureDetector(
onTap: () {
  final videoUrl = _getFHDLink(match['links'] ?? []);
  final channelName = match['Channels']?[0]?['Channel-Name'] ?? "Unknown";
  final qualityLinks = match['links'] ?? [];
  onTap(videoUrl!, channelName, qualityLinks);
},


      child: Container(
        decoration: BoxDecoration(
          color: Color.fromRGBO(2, 31, 48, 1),
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.2),
              spreadRadius: 2,
              blurRadius: 15,
              offset: Offset(0, 5),
            ),
          ],
        ),
        margin: EdgeInsets.only(bottom: 6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // قسم الدوري
            Padding(
              padding: EdgeInsets.symmetric(vertical: 2, horizontal: 5),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // اسم الدوري
                  Flexible(
                    child: Text(
                      league,
                      style: TextStyle(
                        fontFamily: 'RH-ZAK',
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.visible,
                    ),
                  ),
                  SizedBox(width: 8),
                  // شعار الدوري
                  if (cupLogo.isNotEmpty)
                    CachedNetworkImage(
                      imageUrl: cupLogo,
                      width: 28,
                      height: 28,
                      errorWidget: (context, url, error) => Icon(
                        Icons.emoji_events,
                        color: Colors.amber,
                        size: 24,
                      ),
                    )
                  else
                    Icon(Icons.emoji_events, color: Colors.amber, size: 20),
                ],
              ),
            ),

            // خط فاصل
            Container(height: 1, color: Color.fromRGBO(72, 101, 119, .4)),
            // SizedBox(height: 5),
            // تفاصيل المباراة
            Padding(
              padding: EdgeInsets.symmetric(vertical: 2, horizontal: 5),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  // الفريق الأول
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 50,
                        height: 50,
                        decoration: BoxDecoration(shape: BoxShape.circle),
                        child: homeLogo.isNotEmpty
                            ? CachedNetworkImage(
                                imageUrl: homeLogo,
                                width: 48,
                                height: 48,
                                errorWidget: (context, url, error) => Icon(
                                  Icons.people,
                                  size: 25,
                                  color: Colors.white,
                                ),
                              )
                            : Icon(Icons.people, size: 25, color: Colors.white),
                      ),
                      SizedBox(height: 4),
                      SizedBox(
                        width: 100,
                        child: Text(
                          homeTeam,
                          style: TextStyle(
                            fontFamily: 'RH-ZAK',
                            color: Colors.white,
                            fontSize: 16,
                          ),
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),

                  // النتيجة/التوقيت والحالة
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // الحالة مع النقطة الحمراء المتنبضة إذا كانت مباشرة
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (statusKey ==
                              STATUS_LIVE) // إضافة النقطة الحمراء المتنبضة للحالة المباشرة
                            Padding(
                              padding: EdgeInsets.all(8),
                              child: _LiveIndicator(),
                            ),
                          Text(
                            status,
                            style: TextStyle(
                              fontFamily: 'RH-ZAK',
                              color: _getStatusTextColor(statusKey),
                              fontSize: 16,
                              // fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 5),
                      if (statusKey != STATUS_LIVE && statusKey != STATUS_ENDED)
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: Color.fromRGBO(6, 51, 72, 1),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            userTime,
                            style: TextStyle(
                              fontFamily: 'RH-ZAK',
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      if (statusKey == STATUS_LIVE || statusKey == STATUS_ENDED)
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Color.fromRGBO(6, 51, 72, 1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            '$homeScore - $awayScore',
                            style: TextStyle(
                              fontFamily: 'RH-ZAK',
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                    ],
                  ),
                  // الفريق الثاني
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 50,
                        height: 50,
                        decoration: BoxDecoration(shape: BoxShape.circle),
                        child: awayLogo.isNotEmpty
                            ? CachedNetworkImage(
                                imageUrl: awayLogo,
                                width: 48,
                                height: 48,
                                errorWidget: (context, url, error) => Icon(
                                  Icons.people,
                                  size: 25,
                                  color: Colors.white,
                                ),
                              )
                            : Icon(Icons.people, size: 25, color: Colors.white),
                      ),
                      SizedBox(height: 4),
                      SizedBox(
                        width: 100,
                        child: Text(
                          awayTeam,
                          style: TextStyle(
                            fontFamily: 'RH-ZAK',
                            color: Colors.white,
                            fontSize: 16,
                          ),
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            // SizedBox(height: 4),

            // خط فاصل
            Container(height: 1, color: Color.fromRGBO(72, 101, 119, .4)),

            // القناة والمعلق
            Padding(
              padding: EdgeInsets.symmetric(vertical: 6, horizontal: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.live_tv,
                          size: 24,
                          color: Color.fromRGBO(189, 255, 37, 1),
                        ),
                        SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            channel,
                            style: TextStyle(
                              fontFamily: 'RH-ZAK',
                              color: Colors.white,
                              fontSize: 14,
                            ),
                            textAlign: TextAlign.center,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    width: 1,
                    height: 15,
                    color: Color.fromRGBO(72, 101, 119, .4),
                    margin: EdgeInsets.symmetric(horizontal: 6),
                  ),
                  Expanded(
                    child: Row(
                      children: [
                        Icon(
                          Icons.mic,
                          size: 24,
                          color: Color.fromRGBO(189, 255, 37, 1),
                        ),
                        SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            commentator,
                            style: TextStyle(
                              fontFamily: 'RH-ZAK',
                              color: Colors.white,
                              fontSize: 14,
                            ),
                            textAlign: TextAlign.center,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Widget للنقطة الحمراء المتنبضة
class _LiveIndicator extends StatefulWidget {
  @override
  __LiveIndicatorState createState() => __LiveIndicatorState();
}

class __LiveIndicatorState extends State<_LiveIndicator>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    )..repeat(reverse: true);

    _animation = Tween(
      begin: 0.6,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: _animation,
      child: Container(
        width: 10,
        height: 10,
        decoration: BoxDecoration(color: Colors.red, shape: BoxShape.circle),
      ),
    );
  }
}
