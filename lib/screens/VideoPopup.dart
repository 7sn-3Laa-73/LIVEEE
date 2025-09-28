import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:liveee/adMod/Rewarded.dart';
import 'package:liveee/screens/planspage.dart';
import 'package:cached_network_image/cached_network_image.dart';

class VideoPopup extends StatefulWidget {
  final bool showPopup;
  final String channelName;
  final String channelUrl;
  final VoidCallback onHidePopup;
  final Function(List<dynamic>, String) onNavigateToVideo;
  final List<dynamic> channelLinks;
  final Map<String, dynamic>? selectedMatch;
  final String matchStatus;

  const VideoPopup({
    super.key,
    required this.showPopup,
    required this.channelName,
    required this.channelUrl,
    required this.onHidePopup,
    required this.onNavigateToVideo,
    required this.channelLinks,
    required this.selectedMatch,
    required this.matchStatus,
  });

  @override
  State<VideoPopup> createState() => _VideoPopupState();
}

class _VideoPopupState extends State<VideoPopup> {
  String selectedQualityUrl = '';
  String selectedQualityLabel = '';

  @override
  void initState() {
    super.initState();
    // تحميل الإعلان مسبقاً عند فتح البوب أب
    WidgetsBinding.instance.addPostFrameCallback((_) {
      RewardedAdManager.loadRewardedAd();
    });
  }

  void _showQualitySelectionSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return DraggableScrollableSheet(
              initialChildSize: 0.75,
              minChildSize: 0.75,
              maxChildSize: 0.75,
              expand: false,
              builder: (context, scrollController) {
                return Container(
                  decoration: BoxDecoration(
                    color: const Color.fromRGBO(9, 37, 53, 1),
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(20),
                      topRight: Radius.circular(20),
                    ),
                  ),
                  padding: EdgeInsets.all(20),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Center(
                        child: Container(
                          width: 60,
                          height: 5,
                          margin: EdgeInsets.only(bottom: 0),
                          decoration: BoxDecoration(
                            color: Colors.grey[400],
                            borderRadius: BorderRadius.circular(3),
                          ),
                        ),
                      ),
                      Expanded(
                        child: SingleChildScrollView(
                          controller: scrollController,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (widget.selectedMatch != null)
                                _buildMatchCard(widget.selectedMatch!),

                              SizedBox(height: 25),
                              Container(
                                width: double.infinity,
                                alignment: Alignment.centerRight,
                                child: Text(
                                  "choose_quality".tr(),
                                  style: TextStyle(
                                    fontFamily: 'RH-ZAK',
                                    fontSize: 20,
                                    color: Colors.white,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              SizedBox(height: 20),
                              Column(
                                children: widget.channelLinks.map((link) {
                                  String label =
                                      link['resolution']
                                          ?.toString()
                                          .toUpperCase() ??
                                      'unknown_quality'.tr();
                                  String url = link['link']?.toString() ?? '';
                                  bool isSelected = url == selectedQualityUrl;

                                  return Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 14,
                                      vertical: 10,
                                    ),
                                    child: Container(
                                      height: 55,
                                      width: double.infinity,
                                      child: ElevatedButton(
                                        onPressed: () {
                                          setState(() {
                                            selectedQualityUrl = url;
                                            selectedQualityLabel = label;
                                          });
                                        },
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: isSelected
                                              ? const Color.fromRGBO(
                                                  212,
                                                  252,
                                                  0,
                                                  1,
                                                )
                                              : const Color.fromRGBO(
                                                  44,
                                                  73,
                                                  89,
                                                  1,
                                                ),
                                          padding: EdgeInsets.symmetric(
                                            horizontal: 20,
                                            vertical: 16,
                                          ),
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                              12,
                                            ),
                                            side: BorderSide(
                                              color: isSelected
                                                  ? Colors.transparent
                                                  : Colors.transparent,
                                              width: 0,
                                            ),
                                          ),
                                          elevation: 0,
                                        ),
                                        child: Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            Text(
                                              label,
                                              style: TextStyle(
                                                fontFamily: 'RH-ZAK',
                                                color: isSelected
                                                    ? const Color.fromRGBO(
                                                        5,
                                                        28,
                                                        41,
                                                        1,
                                                      )
                                                    : Colors.white70,
                                                fontWeight: FontWeight.bold,
                                                fontSize: 14,
                                              ),
                                            ),
                                            if (isSelected)
                                              Icon(
                                                Icons.check_circle,
                                                color: const Color.fromRGBO(
                                                  5,
                                                  28,
                                                  41,
                                                  1,
                                                ),
                                              ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  );
                                }).toList(),
                              ),
                              SizedBox(height: 10),
                              Padding(
                                padding: const EdgeInsets.all(12.0),
                                child: SizedBox(
                                  width: double.infinity,
                                  child: ElevatedButton(
                                    onPressed: selectedQualityUrl.isNotEmpty
    ? () {
        Navigator.pop(context);
        widget.onNavigateToVideo(
          widget.channelLinks.map((link) {
            return {
              'resolution': link['resolution']?.toString().toUpperCase() ?? 'UNKNOWN',
              'link': link['link']?.toString() ?? '',
              'isSelected': link['link'] == selectedQualityUrl, // الجوده المختاره
            };
          }).toList(),
          widget.channelName,
        );
      }
    : null,

                                    style: ElevatedButton.styleFrom(
                                      backgroundColor:
                                          selectedQualityUrl.isNotEmpty
                                          ? const Color.fromRGBO(212, 252, 0, 1)
                                          : Colors.grey[600],
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(15),
                                      ),
                                      padding: EdgeInsets.symmetric(
                                        vertical: 16,
                                      ),
                                      elevation: 2,
                                    ),
                                    child: Text(
                                      "watch".tr(),
                                      style: TextStyle(
                                        fontFamily: 'RH-ZAK',
                                        color: selectedQualityUrl.isNotEmpty
                                            ? const Color.fromRGBO(5, 28, 41, 1)
                                            : Colors.white70,
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              SizedBox(
                                height:
                                    MediaQuery.of(context).viewInsets.bottom +
                                    25,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            );
          },
        );
      },
    );
  }

  Widget _buildMatchCard(Map<String, dynamic> match) {
    String homeTeam = match['Team-Left']?['Name'] ?? 'unknown'.tr();
    String awayTeam = match['Team-Right']?['Name'] ?? 'unknown'.tr();
    String league = match['Cup-Name'] ?? 'unknown'.tr();
    String leagueLogo = match['Cup-Logo'] ?? '';
    String homeScore = match['Team-Left']?['Goal']?.toString() ?? '0';
    String awayScore = match['Team-Right']?['Goal']?.toString() ?? '0';
    String homeLogo = match['Team-Left']?['Logo'] ?? '';
    String awayLogo = match['Team-Right']?['Logo'] ?? '';
    String status = _getTranslatedStatus(widget.matchStatus);

    return Container(
      height: 150,
      margin: EdgeInsets.fromLTRB(0, 20, 0, 0),
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Color.fromRGBO(4, 27, 41, 0.8),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (leagueLogo.isNotEmpty)
                CachedNetworkImage(
                  imageUrl: leagueLogo,
                  width: 24,
                  height: 24,
                  errorWidget: (context, url, error) =>
                      Icon(Icons.sports_soccer, color: Colors.white, size: 24),
                ),
              SizedBox(width: 8),
              Text(
                league,
                style: TextStyle(
                  fontFamily: 'RH-ZAK',
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
          SizedBox(height: 8),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              Column(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(shape: BoxShape.circle),
                    child: homeLogo.isNotEmpty
                        ? CachedNetworkImage(
                            imageUrl: homeLogo,
                            width: 38,
                            height: 38,
                            errorWidget: (context, url, error) => Icon(
                              Icons.people,
                              size: 20,
                              color: Colors.white,
                            ),
                          )
                        : Icon(Icons.people, size: 20, color: Colors.white),
                  ),
                  SizedBox(height: 4),
                  SizedBox(
                    width: 70,
                    child: Text(
                      homeTeam,
                      style: TextStyle(
                        fontFamily: 'RH-ZAK',
                        color: Colors.white,
                        fontSize: 15,
                      ),
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),

              Column(
                children: [
                  Text(
                    status,
                    style: TextStyle(
                      fontFamily: 'RH-ZAK',
                      color: _getStatusTextColor(widget.matchStatus),
                      fontSize: 18,
                    ),
                  ),
                  SizedBox(height: 10),
                  Text(
                    '$homeScore - $awayScore',
                    style: TextStyle(
                      fontFamily: 'RH-ZAK',
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),

              Column(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(shape: BoxShape.circle),
                    child: awayLogo.isNotEmpty
                        ? CachedNetworkImage(
                            imageUrl: awayLogo,
                            width: 38,
                            height: 38,
                            errorWidget: (context, url, error) => Icon(
                              Icons.people,
                              size: 20,
                              color: Colors.white,
                            ),
                          )
                        : Icon(Icons.people, size: 20, color: Colors.white),
                  ),
                  SizedBox(height: 4),
                  SizedBox(
                    width: 70,
                    child: Text(
                      awayTeam,
                      style: TextStyle(
                        fontFamily: 'RH-ZAK',
                        color: Colors.white,
                        fontSize: 15,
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
        ],
      ),
    );
  }

  String _getTranslatedStatus(String status) {
    switch (status) {
      case 'soon':
        return 'soon'.tr();
      case 'live':
        return 'live'.tr();
      case 'not_started':
        return 'not_started'.tr();
      case 'ended':
        return 'ended'.tr();
      default:
        return status;
    }
  }

  Color _getStatusTextColor(String status) {
    if (status == 'live') {
      return Color.fromRGBO(189, 255, 37, 1);
    } else if (status == 'ended') {
      return Colors.red;
    } else if (status == 'soon') {
      return Colors.orange;
    } else {
      return Colors.white;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.showPopup) return SizedBox.shrink();

    return GestureDetector(
      onTap: widget.onHidePopup,
      child: Container(
        color: Colors.black54,
        width: double.infinity,
        height: double.infinity,
        child: Center(
          child: GestureDetector(
            onTap: () {},
            child: Container(
              width: MediaQuery.of(context).size.width * 0.85,
              constraints: BoxConstraints(
                maxWidth: 400,
                maxHeight: MediaQuery.of(context).size.height * 0.8,
              ),
              padding: EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color.fromRGBO(54, 71, 79, .95),
                borderRadius: BorderRadius.circular(20),
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(height: 15),

                    Icon(
                      Icons.play_circle_filled,
                      size: 60,
                      color: const Color.fromRGBO(212, 252, 0, 1),
                    ),
                    SizedBox(height: 10),
                    Text(
                      "watch_ad_to_view".tr(),
                      style: TextStyle(
                        fontFamily: 'RH-ZAK',
                        color: Colors.white,
                        fontSize: 16,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: 20),

                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () {
                          RewardedAdManager.showRewardedAd(
                            context: context,
                            channelName: widget.channelName,
                            onAdComplete: () {
                              
                            },
                            onAdFailedOrDismissed: () {
                              
                            },
                            onAdWatched: () {},
                            onWithoutAds: () {},
                          );
                          _showQualitySelectionSheet();
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color.fromRGBO(212, 252, 0, 1),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(15),
                          ),
                          padding: EdgeInsets.symmetric(vertical: 15),
                        ),
                        child: Text(
                          "watch_ad".tr(),
                          style: TextStyle(
                            fontFamily: 'RH-ZAK',
                            color: const Color.fromRGBO(5, 28, 41, 1),
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),

                    SizedBox(height: 15),

                    Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(15),
                        border: Border.all(
                          color: const Color.fromRGBO(212, 252, 0, 1),
                          width: 2,
                        ),
                        color: const Color.fromRGBO(74, 89, 96, 1),
                      ),
                      child: TextButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => PlansPage()),
                          );
                        },
                        style: TextButton.styleFrom(
                          padding: EdgeInsets.symmetric(vertical: 15),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30),
                          ),
                        ),
                        child: Text(
                          "watch_without_ads".tr(),
                          style: TextStyle(
                            fontFamily: 'RH-ZAK',
                            color: const Color.fromRGBO(212, 252, 0, 1),
                            fontSize: 16,
                          ),
                        ),
                      ),
                    ),

                    SizedBox(height: 15),

                    TextButton(
                      onPressed: widget.onHidePopup,
                      child: Text(
                        "cancel_button".tr(),
                        style: TextStyle(
                          fontFamily: 'RH-ZAK',
                          color: Colors.white,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
