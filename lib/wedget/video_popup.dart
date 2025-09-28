import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:liveee/adMod/Rewarded.dart';
import 'package:liveee/screens/planspage.dart';

class VideoPopup extends StatefulWidget {
  final bool showPopup;
  final String channelName;
  final String channelLogo;
  final String channelUrl;
  final VoidCallback onHidePopup;
  final Function(List<dynamic>, String) onNavigateToVideo;
  final List<dynamic> channelLinks;

  const VideoPopup({
    super.key,
    required this.showPopup,
    required this.channelName,
    required this.channelLogo,
    required this.channelUrl,
    required this.onHidePopup,
    required this.onNavigateToVideo,
    required this.channelLinks,
  });

  @override
  State<VideoPopup> createState() => _VideoPopupState();
}

class _VideoPopupState extends State<VideoPopup> {
  String selectedQualityUrl = '';
  String selectedQualityLabel = '';

  void _showQualitySelectionSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return DraggableScrollableSheet(
              initialChildSize: 0.65,
              minChildSize: 0.65,
              maxChildSize: 0.65,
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
                      // مؤشر السحب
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
                      // محتوى الصفحة
                      Expanded(
                        child: SingleChildScrollView(
                          controller: scrollController,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Container(
                                    width: 50,
                                    height: 50,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: const Color.fromRGBO(
                                        31,
                                        54,
                                        68,
                                        1,
                                      ),
                                    ),
                                    child:
                                        widget.channelLogo.isNotEmpty &&
                                            widget.channelLogo.startsWith(
                                              'http',
                                            )
                                        ? ClipOval(
                                            child: CachedNetworkImage(
                                              imageUrl: widget.channelLogo,
                                              fit: BoxFit.cover,
                                              placeholder: (context, url) => Center(
                                                child: CircularProgressIndicator(
                                                  strokeWidth: 2,
                                                  valueColor:
                                                      AlwaysStoppedAnimation<
                                                        Color
                                                      >(Colors.white),
                                                ),
                                              ),
                                              errorWidget:
                                                  (context, url, error) =>
                                                      Center(
                                                        child: Icon(
                                                          Icons.live_tv,
                                                          size: 24,
                                                          color: Colors.white54,
                                                        ),
                                                      ),
                                            ),
                                          )
                                        : Center(
                                            child: Icon(
                                              Icons.live_tv,
                                              size: 24,
                                              color: Colors.white54,
                                            ),
                                          ),
                                  ),
                                  SizedBox(width: 12),
                                  Expanded(
                                    child: Text(
                                      widget.channelName,
                                      style: TextStyle(
                                        fontFamily: 'RH-ZAK',
                                        fontSize: 18,
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                      ),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: 25),
                              // العنوان "اختر الدقة"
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
                                            widget.onNavigateToVideo([
                                              {
                                                'resolution':
                                                    selectedQualityLabel,
                                                'link': selectedQualityUrl,
                                              },
                                            ], widget.channelName);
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
                maxWidth: 400, // أقصى عرض للنافذة
                maxHeight:
                    MediaQuery.of(context).size.height *
                    0.8, // أقصى ارتفاع للنافذة
              ),
              padding: EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color.fromRGBO(54, 71, 79, .95),
                borderRadius: BorderRadius.circular(20),
              ),
              child: SingleChildScrollView(
                // جعل المحتوى قابل للتمرير
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // عرض لوجو القناة واسمها
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // لوجو القناة
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: const Color.fromRGBO(31, 54, 68, 1),
                          ),
                          child:
                              widget.channelLogo.isNotEmpty &&
                                  widget.channelLogo.startsWith('http')
                              ? ClipOval(
                                  child: CachedNetworkImage(
                                    imageUrl: widget.channelLogo,
                                    fit: BoxFit.cover,
                                    placeholder: (context, url) => Center(
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        valueColor:
                                            AlwaysStoppedAnimation<Color>(
                                              Colors.white,
                                            ),
                                      ),
                                    ),
                                    errorWidget: (context, url, error) =>
                                        Center(
                                          child: Icon(
                                            Icons.live_tv,
                                            size: 20,
                                            color: Colors.white54,
                                          ),
                                        ),
                                  ),
                                )
                              : Center(
                                  child: Icon(
                                    Icons.live_tv,
                                    size: 20,
                                    color: Colors.white54,
                                  ),
                                ),
                        ),
                        SizedBox(width: 10),

                        // اسم القناة
                        Expanded(
                          child: Text(
                            widget.channelName,
                            style: TextStyle(
                              fontFamily: 'RH-ZAK',
                              fontSize: 16,
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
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

                    // زر شاهد إعلان + فتح نافذة الجودة مباشرة
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () {
                          RewardedAdManager.showRewardedAd(
                            context: context,
                            channelName: widget.channelName,
                            onAdComplete: () {
                              // لو المستخدم شاف الإعلان للآخر
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text("🎉 شوفت الإعلان كامل")),
                              );
                            },
                            onAdFailedOrDismissed: () {
                              // لو الإعلان اتقفل بدري أو فشل
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text("❌ الإعلان لم يكتمل")),
                              );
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

                    // زر شاهد بدون إعلان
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

                    // زر إلغاء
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
