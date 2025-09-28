import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:liveee/Service/channels_service.dart';
import 'package:liveee/adMod/Rewarded.dart';
import 'package:liveee/video/video_player_screen.dart';
import 'package:liveee/wedget/channel_card.dart';
import 'package:liveee/wedget/video_popup.dart';

class ChannelsPage extends StatefulWidget {
  final int categoryId;
  final String categoryName;

  const ChannelsPage({
    super.key,
    required this.categoryId,
    required this.categoryName,
  });

  @override
  _ChannelsPageState createState() => _ChannelsPageState();
}

class _ChannelsPageState extends State<ChannelsPage> {
  List<Map<String, dynamic>> allChannels = [];
  List<Map<String, dynamic>> filteredChannels = [];

  bool isLoading = false;
  String errorMessage = '';
  bool _showPopup = false;
  String _selectedChannelName = '';
  String _selectedChannelUrl = '';
  List<dynamic> _selectedChannelLinks = [];
  String _selectedChannelLogo = '';

  @override
  void initState() {
    super.initState();
    _loadChannels();
    RewardedAdManager.loadRewardedAd();
  }

  @override
  void dispose() {
    RewardedAdManager.dispose();
    super.dispose();
  }

  Future<void> _loadChannels() async {
    if (!mounted) return;

    setState(() {
      isLoading = true;
      errorMessage = '';
    });

    try {
      final channels = await ChannelsService.loadChannels(widget.categoryId);
      if (!mounted) return;

      setState(() {
        allChannels = channels;
        filteredChannels = channels;
        isLoading = false;
        errorMessage = channels.isEmpty ? 'no_channels_available'.tr() : '';
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        errorMessage = e.toString();
        isLoading = false;
        _loadSampleData();
      });
    }
  }

  void _loadSampleData() {
    final sampleChannels = ChannelsService.getSampleData();
    setState(() {
      allChannels = sampleChannels;
      filteredChannels = sampleChannels;
      errorMessage = 'server_unavailable'.tr();
    });
  }

  void _showVideoPopup(List<dynamic> links, String channelName) {
    if (links.isEmpty) return;

    // البحث عن القناة للحصول على اللوجو
    String channelLogo = '';
    for (var channel in allChannels) {
      if (channel['name'] == channelName) {
        channelLogo = channel['logo']?.toString() ?? '';
        break;
      }
    }

    setState(() {
      _selectedChannelUrl = '';
      _selectedChannelName = channelName;
      _selectedChannelLinks = links;
      _selectedChannelLogo = channelLogo;
      _showPopup = true;
    });
  }

  void _navigateToVideoPlayer(List<dynamic> selectedLink, String channelName) {
    if (selectedLink.isEmpty) return;

    // الرابط والجودة الافتراضية التي اختارها المستخدم
    String defaultUrl = selectedLink[0]['link'] ?? '';

    // تمرير كل الجودات للقناة
    Map<String, String> qualityLinks = {};
    for (var link in _selectedChannelLinks) {
      String res = link['resolution']?.toString().toUpperCase() ?? 'UNKNOWN';
      String url = link['link']?.toString() ?? '';
      if (url.isNotEmpty) qualityLinks[res] = url;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => VideoPlayerScreen(
          videoUrl: defaultUrl, // الرابط الافتراضي هو اختيار المستخدم
          channelName: channelName,
          allChannels: allChannels,
          qualityLinks: qualityLinks, // كل الجودات موجودة
        ),
      ),
    );
  }

  void _hideVideoPopup() {
    setState(() {
      _showPopup = false;
    });
  }

  Widget _buildLoadingIndicator() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
          ),
          SizedBox(height: 16),
          Text(
            'loading'.tr(),
            style: TextStyle(fontFamily: 'RH-ZAK', color: Colors.white),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorWidget() {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.wifi_off, size: 64, color: Colors.orange),
            SizedBox(height: 20),
            Text(
              errorMessage,
              style: TextStyle(
                fontFamily: 'RH-ZAK',
                color: Colors.white,
                fontSize: 16,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: _loadChannels,
              icon: Icon(Icons.refresh),
              label: Text(
                'try_again'.tr(),
                style: TextStyle(fontFamily: 'RH-ZAK'),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                foregroundColor: Colors.white,
                padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNoChannelsWidget() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.search_off, size: 64, color: Colors.white54),
          SizedBox(height: 16),
          Text(
            'no_channels_available'.tr(),
            style: TextStyle(
              fontFamily: 'RH-ZAK',
              color: Colors.white54,
              fontSize: 18,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChannelsGrid() {
    final screenWidth = MediaQuery.of(context).size.width;

    return GridView.builder(
      padding: EdgeInsets.only(top: 15, left: 11, right: 11, bottom: 11),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 10,
        mainAxisSpacing: 16,
        childAspectRatio: 0.68,
      ),
      itemCount: filteredChannels.length,
      itemBuilder: (context, index) {
        final channel = filteredChannels[index];
        return ChannelCard(
          channel: channel,
          cardWidth: screenWidth / 3 - 20,
          onTap: _showVideoPopup,
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color.fromRGBO(2, 31, 48, 1),
      appBar: AppBar(
        backgroundColor: Color.fromRGBO(55, 71, 79, 1),
        title: Text(
          widget.categoryName,
          style: TextStyle(fontFamily: 'RH-ZAK', color: Colors.white),
        ),
        centerTitle: true,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Stack(
        children: [
          isLoading
              ? _buildLoadingIndicator()
              : errorMessage.isNotEmpty
              ? _buildErrorWidget()
              : filteredChannels.isEmpty
              ? _buildNoChannelsWidget()
              : _buildChannelsGrid(),
          VideoPopup(
            showPopup: _showPopup,
            channelName: _selectedChannelName,
            channelLogo: _selectedChannelLogo,
            channelUrl: _selectedChannelUrl,
            onHidePopup: _hideVideoPopup,
            onNavigateToVideo: _navigateToVideoPlayer,
            channelLinks: _selectedChannelLinks,
          ),
        ],
      ),
    );
  }
}
