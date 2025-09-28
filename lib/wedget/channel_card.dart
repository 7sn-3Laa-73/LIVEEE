import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:easy_localization/easy_localization.dart';

class ChannelCard extends StatelessWidget {
  final Map<String, dynamic> channel;
  final double cardWidth;
  final Function(List<dynamic>, String) onTap;

  const ChannelCard({
    super.key,
    required this.channel,
    required this.cardWidth,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    String channelName = channel['name'] ?? 'قناة غير معروفة';
    String channelLogo = channel['logo'] ?? '';
    List<dynamic> links = channel['links'] ?? [];
    bool hasLink = links.isNotEmpty; // نتحقق لو فيه أي روابط موجودة

    return Container(
      decoration: BoxDecoration(
        color: Color.fromRGBO(2, 31, 48, 1),
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: Colors.white, width: 0.9),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.4),
            blurRadius: 15,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: hasLink ? () => onTap(links, channelName) : null,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              SizedBox(height: 16),
              SizedBox(
                width: cardWidth * 0.8,
                height: cardWidth * 0.8,
                child: ClipOval(
                  child: Container(
                    color: Color.fromRGBO(31, 54, 68, 1),
                    child: channelLogo.isNotEmpty && channelLogo.startsWith('http')
                        ? CachedNetworkImage(
                            imageUrl: channelLogo,
                            fit: BoxFit.cover,
                            placeholder: (context, url) => Center(
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  Colors.white,
                                ),
                              ),
                            ),
                            errorWidget: (context, url, error) => Center(
                              child: Icon(
                                Icons.live_tv,
                                size: cardWidth * 0.3,
                                color: Colors.white54,
                              ),
                            ),
                          )
                        : Center(
                            child: Icon(
                              Icons.live_tv,
                              size: cardWidth * 0.3,
                              color: Colors.white54,
                            ),
                          ),
                  ),
                ),
              ),
              SizedBox(height: 20),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 8),
                child: SizedBox(
                  width: double.infinity,
                  child: Text(
                    channelName,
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
