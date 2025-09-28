import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:http/http.dart' as http show get;
import 'package:liveee/screens/VideoPopup.dart';
import 'package:liveee/screens/planspage.dart';
import 'package:liveee/video/video_player_screen.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:cached_network_image/cached_network_image.dart';
import '../adMod/ad_manager.dart';
import '../helper/timezone_manager.dart';
import '../wedget/match_card.dart';

class ChannelsssPage extends StatefulWidget {
  const ChannelsssPage({super.key});

  @override
  _ChannelsPageState createState() => _ChannelsPageState();
}

class _ChannelsPageState extends State<ChannelsssPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  List<dynamic> yesterdayMatches = [];
  List<dynamic> todayMatches = [];
  List<dynamic> tomorrowMatches = [];
  bool isLoading = true;
  String errorMessage = '';
  String userTimeZone = 'Africa/Cairo';

  final AdManager _adManager = AdManager();
  final TimezoneManager _timezoneManager = TimezoneManager();

  bool _showPopup = false;
  String? _selectedVideoUrl;
  String? _selectedChannelName;
  Map<String, dynamic> _selectedQualityLinks = {};
  Map<String, dynamic>? _selectedMatch; // إضافة متغير لتخزين المباراة المحددة

  String get _languageCode => context.locale.languageCode;
  String get _apiLanguageCode => _languageCode == 'es' ? 'sp' : _languageCode;

  String get _yesterdayUrl =>
      'https://apis.sting-web.com/apps/3in1/panel/files/$_apiLanguageCode/yesterday.json';
  String get _todayUrl =>
      'https://apis.sting-web.com/apps/3in1/panel/files/$_apiLanguageCode/today.json';
  String get _tomorrowUrl =>
      'https://apis.sting-web.com/apps/3in1/panel/files/$_apiLanguageCode/tomorrow.json';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _timezoneManager.initializeTimeZones();
    _getUserLocation();
    _adManager.loadRewardedAd();
    _adManager.initBannerAd();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _adManager.dispose();
    super.dispose();
  }

  Future<void> _getUserLocation() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        setState(() => userTimeZone = 'Africa/Cairo');
        _loadMatches();
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          setState(() => userTimeZone = 'Africa/Cairo');
          _loadMatches();
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        setState(() => userTimeZone = 'Africa/Cairo');
        _loadMatches();
        return;
      }

      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.medium,
      );

      String timeZoneName = _timezoneManager.getTimeZoneFromCoordinates(
        position.latitude,
        position.longitude,
      );

      setState(() {
        userTimeZone = timeZoneName.isNotEmpty ? timeZoneName : 'Africa/Cairo';
      });

      _loadMatches();
    } catch (e) {
      setState(() => userTimeZone = 'Africa/Cairo');
      _loadMatches();
    }
  }

  Future<void> _loadMatches() async {
    setState(() {
      isLoading = true;
      errorMessage = '';
    });

    try {
      final responses = await Future.wait([
        http.get(Uri.parse(_yesterdayUrl)),
        http.get(Uri.parse(_todayUrl)),
        http.get(Uri.parse(_tomorrowUrl)),
      ]);

      for (int i = 0; i < responses.length; i++) {
        final response = responses[i];

        if (response.statusCode == 200) {
          final data = json.decode(response.body);

          // اطبع كل الماتشات
          for (var match in data['STINGwebAPI']) {
            // اطبع كل الجودات
            if (match['links'] != null) {
              for (var link in match['links']) {
                final label = link['label'];
                final url = link['link'];

                // تجاهل الروابط الفاضية أو placeholder
                if (url != null && url != "#" && url.trim().isNotEmpty) {
                } else {}
              }
            }
          }

          List<dynamic> matches = _extractMatchesFromData(data);
          matches = _sortMatches(matches);

          setState(() {
            if (i == 0) yesterdayMatches = matches;
            if (i == 1) todayMatches = matches;
            if (i == 2) tomorrowMatches = matches;
          });
        } else {
          setState(() {
            errorMessage =
                'فشل تحميل بعض البيانات (كود: ${response.statusCode})';
          });
        }
      }
    } catch (e) {
      setState(() {
        errorMessage = 'خطأ في الاتصال: $e';
        isLoading = false;
      });
      return;
    }

    setState(() => isLoading = false);
  }

  List<dynamic> _extractMatchesFromData(dynamic data) {
    if (data is Map && data.containsKey('STINGwebAPI')) {
      return data['STINGwebAPI'] is List ? data['STINGwebAPI'] : [];
    }
    return [];
  }

  List<dynamic> _sortMatches(List<dynamic> matches) {
    matches.sort((a, b) {
      String statusA = _determineMatchStatus(a);
      String statusB = _determineMatchStatus(b);

      int weightA = _getStatusWeight(statusA);
      int weightB = _getStatusWeight(statusB);

      if (weightA != weightB) return weightA.compareTo(weightB);

      try {
        DateTime timeA = DateTime.parse(a['Time-Start'] ?? '');
        DateTime timeB = DateTime.parse(b['Time-Start'] ?? '');
        return timeA.compareTo(timeB);
      } catch (e) {
        return 0;
      }
    });

    return matches;
  }

  int _getStatusWeight(String status) {
    switch (status) {
      case MatchCard.STATUS_SOON:
        return 1;
      case MatchCard.STATUS_LIVE:
        return 2;
      case MatchCard.STATUS_NOT_STARTED:
        return 3;
      case MatchCard.STATUS_ENDED:
        return 4;
      default:
        return 5;
    }
  }

  String _determineMatchStatus(Map<String, dynamic> match) {
    final String status = match['Match-Status'] ?? MatchCard.STATUS_NOT_STARTED;

    if (status == MatchCard.STATUS_LIVE || status == MatchCard.STATUS_ENDED)
      return status;

    try {
      final String startTimeStr = match['Time-Start'] ?? '';
      final String endTimeStr = match['Time-End'] ?? '';

      if (startTimeStr.isEmpty || endTimeStr.isEmpty)
        return MatchCard.STATUS_NOT_STARTED;

      DateTime startTime = DateTime.parse(startTimeStr);
      DateTime endTime = DateTime.parse(endTimeStr);

      final userLocation = tz.getLocation(userTimeZone);
      final userStartTime = tz.TZDateTime.from(startTime, userLocation);
      final userEndTime = tz.TZDateTime.from(endTime, userLocation);
      final userNow = tz.TZDateTime.now(userLocation);

      Duration timeUntilStart = userStartTime.difference(userNow);

      if (userNow.isAfter(userEndTime)) return MatchCard.STATUS_ENDED;
      if (userNow.isAfter(userStartTime) && userNow.isBefore(userEndTime))
        return MatchCard.STATUS_LIVE;
      if (timeUntilStart.inMinutes <= 30 && timeUntilStart.inMinutes > 0)
        return MatchCard.STATUS_SOON;

      return MatchCard.STATUS_NOT_STARTED;
    } catch (e) {
      return MatchCard.STATUS_NOT_STARTED;
    }
  }

  String _convertToUserTime(String dateTimeStr, String timeZoneOffset) {
    return _timezoneManager.convertToUserTime(
      dateTimeStr,
      userTimeZone,
      _languageCode,
    );
  }

  void _showVideoPopup(
    String videoUrl,
    String channelName,
    List<dynamic> qualityLinks,
    Map<String, dynamic> match, // إضافة المباراة كمعامل
  ) {
    setState(() {
      _selectedVideoUrl = videoUrl;
      _selectedChannelName = channelName;
      _selectedQualityLinks = {
        for (var link in qualityLinks)
          (link['label'] ?? 'unknown'): link['link'] ?? '',
      };
      _selectedMatch = match; // تخزين المباراة المحددة
      _showPopup = true;
    });
  }

  void _hideVideoPopup() {
    setState(() {
      _showPopup = false;
      _selectedVideoUrl = null;
      _selectedChannelName = null;
      _selectedQualityLinks = {};
      _selectedMatch = null;
    });
  }

  void _navigateToVideoPlayer() {
    if (_selectedVideoUrl != null && _selectedChannelName != null) {
      _hideVideoPopup();
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => VideoPlayerScreen(
            videoUrl: _selectedVideoUrl!,
            channelName: _selectedChannelName!,
            allChannels: _getAllChannels(),
            qualityLinks: _selectedQualityLinks,
          ),
        ),
      );
    }
  }

  List<Map<String, dynamic>> _getAllChannels() {
    List<Map<String, dynamic>> allChannels = [];
    void addChannelsFromMatches(List<dynamic> matches) {
      for (var match in matches) {
        if (match is Map<String, dynamic>) {
          final channels = match['Channels'] ?? [];
          if (channels is List) {
            for (var channel in channels) {
              if (channel is Map<String, dynamic>) {
                allChannels.add({
                  'name': channel['Channel-Name'] ?? 'Unknown Channel',
                  'logo': channel['Channel-Logo'] ?? '',
                  'links': channel['Channel-Links'] ?? [],
                });
              }
            }
          }
        }
      }
    }

    addChannelsFromMatches(yesterdayMatches);
    addChannelsFromMatches(todayMatches);
    addChannelsFromMatches(tomorrowMatches);

    return allChannels;
  }

  Widget _buildBody() {
    if (isLoading) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(color: Color.fromRGBO(189, 255, 37, 1)),
            SizedBox(height: 20),
            Text(
              'loading_matches'.tr(),
              style: TextStyle(
                color: Colors.white,
                fontFamily: 'RH-ZAK',
                fontSize: 16,
              ),
            ),
          ],
        ),
      );
    }

    if (errorMessage.isNotEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 48, color: Colors.orange),
            SizedBox(height: 16),
            Text(
              errorMessage,
              style: TextStyle(
                color: Colors.white,
                fontFamily: 'RH-ZAK',
                fontSize: 14,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 16),
            ElevatedButton(
              onPressed: _loadMatches,
              style: ElevatedButton.styleFrom(
                backgroundColor: Color.fromRGBO(189, 255, 37, 1),
                foregroundColor: Colors.black,
              ),
              child: Text('retry'.tr(), style: TextStyle(fontFamily: 'RH-ZAK')),
            ),
          ],
        ),
      );
    }

    return TabBarView(
      controller: _tabController,
      children: [
        _buildMatchesList(yesterdayMatches),
        _buildMatchesList(todayMatches),
        _buildMatchesList(tomorrowMatches),
      ],
    );
  }

  Widget _buildMatchesList(List<dynamic> matches) {
    if (matches.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.event_busy, size: 24, color: Colors.white54),
            SizedBox(height: 16),
            Text(
              'no_matches'.tr(),
              style: TextStyle(
                fontFamily: 'RH-ZAK',
                color: Colors.white54,
                fontSize: 16,
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadMatches,
      backgroundColor: Color.fromRGBO(6, 40, 59, 1),
      color: Color.fromRGBO(189, 255, 37, 1),
      child: ListView.builder(
        padding: EdgeInsets.all(12),
        itemCount:
            matches.length + (matches.length ~/ 3), // نضيف عنصر لكل 3 مباريات
        itemBuilder: (context, index) {
          if ((index + 1) % 4 == 0) {
            // كل 4 عنصر نضع Banner (بعد كل 3 مباريات)
            return Container(
              height: 70,
              child: _adManager.buildBannerAdWidget(),
            );
          }

          // حساب index المباراة الصحيح بعد إدراج Banner
          int matchIndex = index - (index ~/ 4);
          final match = matches[matchIndex];

          return MatchCard(
            match: match is Map<String, dynamic> ? match : {},
            userTimeZone: userTimeZone,
            languageCode: _languageCode,
            onTap: (videoUrl, channelName, qualityLinks) {
              _showVideoPopup(
                videoUrl,
                channelName,
                qualityLinks,
                match,
              ); // إضافة المباراة
            },
            convertToUserTime: _convertToUserTime,
            determineMatchStatus: _determineMatchStatus,
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isRTL = _languageCode == 'ar';

    return Scaffold(
      backgroundColor: Color.fromRGBO(11, 58, 85, 0.473),
      appBar: null,
      body: Stack(
        children: [
          Column(
            children: [
              Container(
                color: Color.fromRGBO(30, 39, 43, 1),
                child: TabBar(
                  controller: _tabController,
                  indicatorColor: Colors.white,
                  labelColor: Colors.white,
                  unselectedLabelColor: Colors.white70,
                  tabs: [
                    Tab(
                      child: Text(
                        'yesterday'.tr(),
                        style: TextStyle(fontFamily: 'RH-ZAK'),
                      ),
                    ),
                    Tab(
                      child: Text(
                        'today'.tr(),
                        style: TextStyle(fontFamily: 'RH-ZAK'),
                      ),
                    ),
                    Tab(
                      child: Text(
                        'tomorrow'.tr(),
                        style: TextStyle(fontFamily: 'RH-ZAK'),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(child: _buildBody()),
            ],
          ),

          // هنا بقى الـ Popup يتعرض فوق الكل
          if (_showPopup)
            Positioned.fill(
              child: VideoPopup(
                showPopup: _showPopup,
                channelName: _selectedChannelName ?? '',
                channelUrl: _selectedVideoUrl ?? '',
                onHidePopup: _hideVideoPopup,
                onNavigateToVideo:
                    (List<dynamic> selectedLinks, String channelName) {
                      if (selectedLinks.isNotEmpty) {
                        final selectedLink = selectedLinks[0];
                        if (selectedLink is Map<String, dynamic>) {
                          final videoUrl =
                              selectedLink['link']?.toString() ?? '';
                          if (videoUrl.isNotEmpty) {
                            _hideVideoPopup();
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => VideoPlayerScreen(
                                  videoUrl: videoUrl,
                                  channelName: channelName,
                                  allChannels: _getAllChannels(),
                                  qualityLinks: _selectedQualityLinks,
                                ),
                              ),
                            );
                          }
                        }
                      }
                    },
                channelLinks: _selectedQualityLinks.entries.map((entry) {
                  return {'resolution': entry.key, 'link': entry.value};
                }).toList(),
                selectedMatch: _selectedMatch, // تمرير المباراة المحددة
                matchStatus: _determineMatchStatus(
                  _selectedMatch ?? {},
                ), // أضف هذا السطر
              ),
            ),
        ],
      ),
    );
  }
}
