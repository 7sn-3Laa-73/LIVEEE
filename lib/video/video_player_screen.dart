import 'dart:async';
import 'package:flutter/material.dart';
import 'package:liveee/video/wedget.dart';
import 'package:video_player/video_player.dart';
import 'package:chewie/chewie.dart';
import 'package:flutter/services.dart';
import 'package:floating/floating.dart';
import 'package:wakelock_plus/wakelock_plus.dart';
import 'package:screen_protector/screen_protector.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:ffmpeg_kit_flutter_new/ffmpeg_kit.dart';

class QualityOption {
  final String label;
  final String url;

  const QualityOption({required this.label, required this.url});
}

class VideoSizeOption {
  final String label;
  final double width;
  final double height;
  final BoxFit fit;
  final String? url;

  const VideoSizeOption({
    required this.label,
    required this.width,
    required this.height,
    this.fit = BoxFit.contain,
    this.url,
  });
}

class VideoPlayerScreen extends StatefulWidget {
  final String videoUrl;
  final String channelName;
  final Map<String, dynamic> qualityLinks; // تم التعديل هنا
  final List<Map<String, dynamic>> allChannels;

  const VideoPlayerScreen({
    Key? key,
    required this.videoUrl,
    required this.channelName,
    required this.allChannels,
    required this.qualityLinks,
  }) : super(key: key);

  @override
  _VideoPlayerScreenState createState() => _VideoPlayerScreenState();
}

class _VideoPlayerScreenState extends State<VideoPlayerScreen> {
  late VideoPlayerController _videoPlayerController;
  late ChewieController _chewieController;
  bool _isLoading = true;
  bool _isMuted = false;
  String _currentQuality = 'Auto';
  bool _showControls = true;
  bool _isFFmpegRecording = false;
  String? _ffmpegFilePath;
  int? _ffmpegSessionId;
  Timer? _hideTimer;
  String _currentSize = "Defult";
  bool _showCustomSizeDialog = false;
  double _customWidth = 400;
  double _customHeight = 300;
  String? _selectedChannelName;
  String? _selectedChannelUrl;
  double _currentVolume = 1.0; // 👈 الصوت الافتراضي 100%

  final Floating _floating = Floating();
  final List<VideoSizeOption> _sizeOptions = const [
    VideoSizeOption(
      label: "Defult",
      width: double.infinity,
      height: double.infinity,
      fit: BoxFit.cover,
    ),
    VideoSizeOption(
      label: '4:3',
      width: 1024,
      height: 768,
      fit: BoxFit.contain,
    ),
  ];

  List<QualityOption> get _qualityOptions {
    final options = <QualityOption>[];

    // إضافة كل الجودات من qualityLinks
    widget.qualityLinks.forEach((quality, url) {
      options.add(QualityOption(label: quality, url: url));
    });

    // تأكد من وجود الجودة الافتراضية (videoUrl) حتى لو مش موجودة في qualityLinks
    if (!options.any((q) => q.url == widget.videoUrl)) {
      options.insert(0, QualityOption(label: "Default", url: widget.videoUrl));
    }

    return options;
  }

  @override
  void initState() {
    super.initState();
    _selectedChannelName = widget.channelName;
    _selectedChannelUrl = widget.videoUrl;

    // ضبط الجودة الافتراضية: الجودة اللي اختارها المستخدم من videoPup
    final defaultQuality = _qualityOptions.firstWhere(
      (q) => q.url == widget.videoUrl, // لو رابط الفيديو يطابق الجودة المختارة
      orElse: () => _qualityOptions.first, // أو أول جودة موجودة
    );
    _currentQuality = defaultQuality.label;
    _selectedChannelUrl = defaultQuality.url; // link الخاص بالجودة الافتراضية

    _setupScreenOrientation();
    _initializePlayer();
    _startHideTimer();
    _enableScreenProtection();
    WakelockPlus.enable();
  }

  void _setupScreenOrientation() {
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.manual, overlays: []);
  }

  Future<void> _enableScreenProtection() async {
    try {
      // await ScreenProtector.preventScreenshotOn();
    } catch (e) {
    }
  }

  Future<void> _disableScreenProtection() async {
    try {
      await ScreenProtector.preventScreenshotOff();
    } catch (e) {
    }
  }

  Future<void> _initializePlayer() async {
    try {
      _videoPlayerController = VideoPlayerController.network(
        _selectedChannelUrl!,
      );
      await _videoPlayerController.initialize();

      _chewieController = ChewieController(
        videoPlayerController: _videoPlayerController,
        autoPlay: true,
        looping: false,
        allowFullScreen: false,
        allowMuting: true,
        showControls: false,
        placeholder: _buildLoadingPlaceholder(),
        errorBuilder: _buildErrorWidget,
      );

      setState(() => _isLoading = false);
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  Widget _buildLoadingPlaceholder() {
    return Container(
      color: Colors.black,
      child: Center(
        child: Container(
          width: 60,
          height: 60,
          decoration: const BoxDecoration(
            color: Colors.black54,
            shape: BoxShape.circle,
          ),
          child: const CircularProgressIndicator(
            strokeWidth: 2,
            valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
          ),
        ),
      ),
    );
  }

  Widget _buildErrorWidget(BuildContext context, String errorMessage) {
    return Container(
      color: Colors.black,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: Colors.red.withOpacity(0.2),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.error, size: 40, color: Colors.red),
            ),
            const SizedBox(height: 16),
            const Text(
              'فشل في تشغيل القناة',
              style: TextStyle(
                fontFamily: 'RH-ZAK',
                color: Colors.white,
                fontSize: 18,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              errorMessage,
              style: const TextStyle(color: Colors.white70, fontSize: 14),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _initializePlayer,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: Colors.black,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
              ),
              child: const Text(
                'إعادة المحاولة',
                style: TextStyle(fontFamily: 'RH-ZAK'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _changeChannel(String newName, String newUrl) async {
    setState(() {
      _isLoading = true;
      _selectedChannelName = newName;
      _selectedChannelUrl = newUrl;
    });

    await _videoPlayerController.dispose();
    _chewieController.dispose();
    await _initializePlayer();
  }

  Future<void> _enterPipMode() async {
    final status = await _floating.enable(
      ImmediatePiP(aspectRatio: Rational.landscape()),
    );
  }

  Future<void> _toggleFFmpegRecording() async {
    try {
      if (_isFFmpegRecording) {
        await _stopFFmpegRecording();
      } else {
        await _startFFmpegRecording();
      }
    } catch (e) {
      _showSnackBar('خطأ في التسجيل: $e', Colors.red);
    }
  }

  Future<void> _startFFmpegRecording() async {
    try {
      final status = await Permission.storage.request();
      if (!status.isGranted) {
        _showSnackBar('يجب منح إذن التخزين للتسجيل', Colors.red);
        return;
      }

      final directory = await getExternalStorageDirectory();
      final filePath =
          "${directory?.path}/recorded_${DateTime.now().millisecondsSinceEpoch}.mp4";

      setState(() {
        _ffmpegFilePath = filePath;
        _isFFmpegRecording = true;
      });

      await _disableScreenProtection();

      final command = "-i \"${_selectedChannelUrl}\" -c copy -y \"$filePath\"";

      final session = await FFmpegKit.executeAsync(command);
      _ffmpegSessionId = session.getSessionId();

      session.getReturnCode().then((returnCode) {
        if (returnCode != null && returnCode.isValueSuccess()) {
          _showSnackBar('تم حفظ التسجيل بنجاح', Colors.green);
        } else {
          _showSnackBar(
            'فشل في التسجيل: ${returnCode?.getValue()}',
            Colors.red,
          );
        }

        setState(() => _isFFmpegRecording = false);
        _enableScreenProtection();
      });
    } catch (e) {
      setState(() => _isFFmpegRecording = false);
      await _enableScreenProtection();
      _showSnackBar('خطأ في بدء التسجيل: $e', Colors.red);
    }
  }

  Future<void> _stopFFmpegRecording() async {
    try {
      if (_ffmpegSessionId != null) {
        await FFmpegKit.cancel(_ffmpegSessionId!);
      }

      setState(() => _isFFmpegRecording = false);

      await _enableScreenProtection();
      _showSnackBar('تم إيقاف التسجيل', Colors.blue);
    } catch (e) {
      _showSnackBar('خطأ في إيقاف التسجيل: $e', Colors.red);
    }
  }

  void _showSnackBar(String message, Color backgroundColor) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: backgroundColor),
    );
  }

  void _toggleMute() {
    setState(() {
      _isMuted = !_isMuted;
      _videoPlayerController.setVolume(_isMuted ? 0.0 : 1.0);
    });
  }

  Future<void> _changeQuality(QualityOption quality) async {
    setState(() {
      _isLoading = true;
      _currentQuality = quality.label;
    });

    final bool wasPlaying = _videoPlayerController.value.isPlaying;
    final Duration currentPosition = _videoPlayerController.value.position;

    await _videoPlayerController.pause();
    await _videoPlayerController.dispose();
    _chewieController.dispose();

    _videoPlayerController = VideoPlayerController.network(quality.url);

    try {
      await _videoPlayerController.initialize();

      _chewieController = ChewieController(
        videoPlayerController: _videoPlayerController,
        autoPlay: wasPlaying,
        looping: false,
        allowFullScreen: false,
        allowMuting: true,
        showControls: false,
      );

      if (currentPosition.inMilliseconds > 0) {
        await _videoPlayerController.seekTo(currentPosition);
      }

      setState(() => _isLoading = false);
    } catch (e) {
      setState(() => _isLoading = false);

      _showSnackBar('فشل في تحميل الجودة المحددة', Colors.red);

      final previousQuality = _qualityOptions.firstWhere(
        (opt) => opt.label == _currentQuality,
        orElse: () => _qualityOptions.first,
      );
      _changeQuality(previousQuality);
    }
  }

  void _changeSize(VideoSizeOption sizeOption) {
    setState(() {
      _currentSize = sizeOption.label;
    });
  }

  Widget _buildVideoContainer() {
    final selectedSize = _sizeOptions.firstWhere(
      (option) => option.label == _currentSize,
      orElse: () => _sizeOptions.first,
    );

    if (selectedSize.label == "Defult") {
      return SizedBox.expand(
        child: FittedBox(
          fit: BoxFit.cover,
          child: SizedBox(
            width: _videoPlayerController.value.size.width,
            height: _videoPlayerController.value.size.height,
            child: Chewie(controller: _chewieController),
          ),
        ),
      );
    } else {
      return Container(
        width: selectedSize.width,
        height: selectedSize.height,
        color: Colors.black,
        child: FittedBox(
          fit: selectedSize.fit,
          child: SizedBox(
            width: _videoPlayerController.value.size.width,
            height: _videoPlayerController.value.size.height,
            child: Chewie(controller: _chewieController),
          ),
        ),
      );
    }
  }

  void _reloadVideo() {
    setState(() => _isLoading = true);
    _videoPlayerController.dispose();
    _chewieController.dispose();
    _initializePlayer();
  }

  void _startHideTimer() {
    _hideTimer?.cancel();
    _hideTimer = Timer(const Duration(seconds: 3), () {
      setState(() {
        _showControls = false;
      });
    });
  }

  void _onTapScreen() {
    setState(() {
      _showControls = !_showControls;
    });
    if (_showControls) {
      _startHideTimer();
    }
  }

  void _seekForward() {
    final newPosition =
        _videoPlayerController.value.position + const Duration(seconds: 10);
    _videoPlayerController.seekTo(
      newPosition < _videoPlayerController.value.duration
          ? newPosition
          : _videoPlayerController.value.duration,
    );
  }

  void _seekBackward() {
    final newPosition =
        _videoPlayerController.value.position - const Duration(seconds: 10);
    _videoPlayerController.seekTo(
      newPosition > Duration.zero ? newPosition : Duration.zero,
    );
  }

  @override
  void dispose() {
    _videoPlayerController.dispose();
    _chewieController.dispose();
    _hideTimer?.cancel();

    if (_isFFmpegRecording) {
      _stopFFmpegRecording();
    }

    _disableScreenProtection();

    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);

    SystemChrome.setEnabledSystemUIMode(
      SystemUiMode.manual,
      overlays: SystemUiOverlay.values,
    );

    WakelockPlus.disable();

    super.dispose();
  }

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, "0");
    final twoDigitMinutes = twoDigits(duration.inMinutes.remainder(60));
    final twoDigitSeconds = twoDigits(duration.inSeconds.remainder(60));
    return "${twoDigits(duration.inHours)}:$twoDigitMinutes:$twoDigitSeconds";
  }

  Widget _buildCircleButton({
    required IconData icon,
    VoidCallback? onTap,
    String? tooltip,
    double size = 25,
    double iconSize = 15,
    Color iconColor = Colors.white, // الافتراضي: أيقونة بيضاء
    Color backgroundColor = Colors.transparent, // الافتراضي: بدون خلفية
  }) {
    return Tooltip(
      message: tooltip ?? '',
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: backgroundColor,
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: iconColor, size: iconSize),
        ),
      ),
    );
  }

  Widget _buildVolumeControl({required double opacity}) {
    return AnimatedOpacity(
      opacity: opacity,
      duration: const Duration(milliseconds: 300),
      child: Row(
        textDirection: TextDirection.ltr, // ← هذا يجعل ترتيب الأزرار ثابت

        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // أيقونة الصوت على اليسار
          GestureDetector(
            onTap: () {
              setState(() {
                _currentVolume = _currentVolume == 0 ? 1.0 : 0.0;
                _videoPlayerController.setVolume(_currentVolume);
              });
            },
            child: Icon(
              _currentVolume == 0 ? Icons.volume_off : Icons.volume_mute,
              color: Colors.white,
              size: 24,
            ),
          ),

          // شريط الصوت مباشرة بعد الأيقونة
          SizedBox(
            width: 150, // الحجم المناسب
            child: SliderTheme(
              data: SliderTheme.of(context).copyWith(
                trackHeight: 2,
                thumbShape: RoundSliderThumbShape(enabledThumbRadius: 8),
                overlayShape: RoundSliderOverlayShape(overlayRadius: 14),
                thumbColor: Colors.white,
                activeTrackColor: Colors.white,
                inactiveTrackColor: Colors.white54,
              ),
              child: Slider(
                value: _currentVolume,
                min: 0.0,
                max: 1.0,
                divisions: 10,
                onChanged: (value) {
                  setState(() {
                    _currentVolume = value;
                    _videoPlayerController.setVolume(value);
                  });
                },
              ),
            ),
          ),

          // أيقونة الكتم مباشرة بعد شريط الصوت
          Icon(
            _currentVolume == 0
                ? Icons.volume_off
                : _currentVolume < 0.5
                ? Icons.volume_down
                : Icons.volume_up,
            color: Colors.white,
            size: 24,
          ),
        ],
      ),
    );
  }

  Widget _buildQualityDropdown() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(8)),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: _currentQuality,
          dropdownColor: const Color.fromARGB(255, 0, 0, 0),
          // نخلي الأيقونة الأصلية مخفية
          icon: const SizedBox.shrink(),
          style: const TextStyle(
            color: Colors.white,
            fontSize: 14,
            fontFamily: 'RH-ZAK',
          ),
          items: _qualityOptions.map((QualityOption option) {
            return DropdownMenuItem<String>(
              value: option.label,
              child: Row(
                textDirection: TextDirection.ltr, // يثبت الاتجاه
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // الصورة تبقى ناحية الشمال
                  SizedBox(
                    width: 24,
                    height: 24,
                    child: Image.asset(
                      'assets/image/777.png', // غير المسار ده لمسار الصورة عندك
                      fit: BoxFit.contain,
                    ),
                  ),
                  const SizedBox(width: 4),
                  // النص ناحية اليمين
                  Text(
                    option.label,
                    style: const TextStyle(color: Colors.white, fontSize: 14),
                  ),
                ],
              ),
            );
          }).toList(),
          onChanged: (String? newValue) {
            if (newValue != null) {
              final selectedQuality = _qualityOptions.firstWhere(
                (option) => option.label == newValue,
              );
              _changeQuality(selectedQuality);
            }
          },
        ),
      ),
    );
  }

  Widget _buildSizeDropdown() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(8)),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: _currentSize,
          dropdownColor: const Color.fromARGB(255, 0, 0, 0),
          // نخلي الأيقونة الأصلية شفافة علشان ما تظهرش مرتين
          icon: const SizedBox.shrink(),
          style: const TextStyle(
            color: Colors.white,
            fontSize: 14,
            fontFamily: 'RH-ZAK',
          ),
          items: _sizeOptions.map((VideoSizeOption option) {
            return DropdownMenuItem<String>(
              value: option.label,
              child: Row(
                textDirection: TextDirection.ltr, // يثبت الاتجاه

                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Image.asset(
                    'assets/image/666.png', // مسار الصورة
                    width: 24, // عرض الصورة
                    height: 24, // ارتفاع الصورة
                    // color: Colors.white, // لو عايز تغير لون الصورة (اختياري)
                  ),
                  const SizedBox(width: 12),
                  Text(
                    option.label,
                    style: const TextStyle(fontSize: 16, color: Colors.white),
                  ),
                ],
              ),
            );
          }).toList(),
          onChanged: (String? newValue) {
            if (newValue != null) {
              final selectedSize = _sizeOptions.firstWhere(
                (option) => option.label == newValue,
              );
              _changeSize(selectedSize);
            }
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: PiPSwitcher(
        childWhenDisabled: _buildMainContent(),
        childWhenEnabled: _buildPipContent(),
      ),
    );
  }

  Widget _buildMainContent() {
    if (_isLoading || !_videoPlayerController.value.isInitialized) {
      return const Center(
        child: CircularProgressIndicator(
          strokeWidth: 2,
          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
        ),
      );
    }

    return Stack(
      children: [
        GestureDetector(onTap: _onTapScreen, child: _buildVideoContainer()),

        if (_isFFmpegRecording) _buildRecordingIndicator(),

        _buildTopControls(),
        _buildCenterControls(),
        _buildBottomControls(),
        Positioned(
          bottom: 23,
          right: 16,
          child: _buildVolumeControl(opacity: _showControls ? 1.0 : 0.0),
        ),
      ],
    );
  }

  String _getBestLink(List<dynamic> links) {
    if (links.isEmpty) return '';

    for (var link in links) {
      if (link is Map) {
        String resolution = link['resolution']?.toString().toLowerCase() ?? '';
        String linkUrl = link['link']?.toString() ?? '';

        if (resolution == 'fhd') return linkUrl;
      }
    }

    for (var link in links) {
      if (link is Map) {
        String resolution = link['resolution']?.toString().toLowerCase() ?? '';
        String linkUrl = link['link']?.toString() ?? '';

        if (resolution == 'hd') return linkUrl;
      }
    }

    for (var link in links) {
      if (link is Map) {
        String linkUrl = link['link']?.toString() ?? '';
        if (linkUrl.isNotEmpty) return linkUrl;
      }
    }

    return '';
  }

  Widget _buildRecordingIndicator() {
    return Positioned(
      top: 10,
      left: 10,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 2),
              color: Colors.transparent,
            ),
          ),
          Container(
            width: 16,
            height: 16,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopControls() {
    return Positioned(
      top: 0,
      left: 20,
      right: 20,
      child: AnimatedOpacity(
        opacity: _showControls ? 1.0 : 0.0,
        duration: const Duration(milliseconds: 300),
        child: Container(
          child: Row(
            textDirection: TextDirection.ltr, // ← هذا يجعل ترتيب الأزرار ثابت

            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // المجموعة اليسرى (تسجيل، صوت، حجم)
              Row(
                textDirection:
                    TextDirection.ltr, // ← هذا يجعل ترتيب الأزرار ثابت

                children: [
                  Container(
                    padding: const EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2),
                    ),
                    child: _buildCircleButton(
                      icon: _isFFmpegRecording
                          ? Icons.stop
                          : Icons.fiber_manual_record,
                      onTap: () {
                        if (!_isFFmpegRecording) {
                          showDialog(
                            context: context,
                            barrierColor: Colors.black.withOpacity(0.5),
                            builder: (context) {
                              return AlertDialog(
                                backgroundColor: Colors.black87,
                                title: const Text(
                                  "تسجيل الفيديو",
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontFamily: 'RH-ZAK',
                                  ),
                                  textAlign: TextAlign.right,
                                ),
                                content: const Text(
                                  "هل تريد بدء تسجيل هذا الفيديو؟",
                                  style: TextStyle(
                                    color: Colors.white70,
                                    fontFamily: 'RH-ZAK',
                                  ),
                                  textAlign: TextAlign.right,
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: () => Navigator.pop(context),
                                    child: const Text(
                                      "إلغاء",
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontFamily: 'RH-ZAK',
                                      ),
                                    ),
                                  ),
                                  TextButton(
                                    onPressed: () {
                                      Navigator.pop(context);
                                      _toggleFFmpegRecording();
                                    },
                                    child: const Text(
                                      "موافق",
                                      style: TextStyle(
                                        color: Colors.red,
                                        fontFamily: 'RH-ZAK',
                                      ),
                                    ),
                                  ),
                                ],
                              );
                            },
                          );
                        } else {
                          _toggleFFmpegRecording();
                        }
                      },
                      iconColor: _isFFmpegRecording ? Colors.red : Colors.white,
                      tooltip: 'تسجيل الفيديو',
                      size: 15,
                      iconSize: 15,
                    ),
                  ),

                  const SizedBox(width: 18),
                  _buildCircleButton(
                    icon: _isMuted ? Icons.volume_off : Icons.volume_up,
                    onTap: _toggleMute,
                    tooltip: _isMuted ? 'إعادة الصوت' : 'كتم الصوت',
                    size: 30,
                    iconSize: 25,
                  ),
                  const SizedBox(width: 5),
                  _buildSizeDropdown(),
                ],
              ),

              // قائمة القنوات (في المنتصف)
              Expanded(
                child: Align(
                  alignment: Alignment.center,
                  child: GestureDetector(
                    onTap: () {
                      showDialog(
                        context: context,
                        barrierColor: Colors.black.withOpacity(0.5),
                        builder: (context) {
                          return const FeatureDialog(
                            title: "ميزة مميزة",
                            featureName: "تبديل القنوات",
                            description:
                                "قم بتبديل القنوات بسهولة\nواستمتع بمحتوى متنوع في أي وقت",
                          );
                        },
                      );
                    },
                    child: Container(
                      width: 250,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          dropdownColor: Colors.black87,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontFamily: 'RH-ZAK',
                          ),
                          value: _selectedChannelName,
                          icon: const SizedBox(),
                          items: widget.allChannels.map((channel) {
                            return DropdownMenuItem<String>(
                              value: channel["name"],
                              child: Text(channel["name"]!),
                            );
                          }).toList(),
                          selectedItemBuilder: (context) {
                            return widget.allChannels.map((channel) {
                              return Row(
                                textDirection: TextDirection
                                    .ltr, // ← هذا يجعل ترتيب الأزرار ثابت

                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.arrow_drop_down,
                                    size: 16,
                                    color: Colors.white,
                                  ),
                                  const SizedBox(width: 16),
                                  Text(channel["name"]!),
                                ],
                              );
                            }).toList();
                          },
                          onChanged: (newName) {
                            final selected = widget.allChannels.firstWhere(
                              (c) => c["name"] == newName,
                            );
                            final bestLink = _getBestLink(
                              selected["links"] ?? [],
                            );
                            _changeChannel(selected["name"]!, bestLink);
                          },
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              // المجموعة اليمنى (إعادة تحميل، خروج)
              Row(
                textDirection:
                    TextDirection.ltr, // ← هذا يجعل ترتيب الأزرار ثابت

                children: [
                  _buildCircleButton(
                    icon: Icons.refresh,
                    onTap: _reloadVideo,
                    tooltip: 'إعادة المحاولة',
                    size: 20,
                    iconSize: 15,
                    iconColor: Colors.black,
                    backgroundColor: Colors.white,
                  ),
                  const SizedBox(width: 22),
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      width: 25,
                      height: 25,
                      decoration: const BoxDecoration(shape: BoxShape.circle),
                      child: Icon(
                        Directionality.of(context) == TextDirection.rtl
                            ? Icons.arrow_back_ios
                            : Icons.arrow_forward_ios,
                        color: Colors.white,
                        size: 26,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCenterControls() {
    return AnimatedOpacity(
      opacity: _showControls ? 1.0 : 0.0,
      duration: const Duration(milliseconds: 300),
      child: Align(
        alignment: Alignment.bottomCenter,
        child: Padding(
          padding: const EdgeInsets.only(bottom: 15),
          child: Row(
            textDirection: TextDirection.ltr, // ← هذا يجعل ترتيب الأزرار ثابت

            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildSeekButton(
                imagePath: 'assets/image/222.png', // صورة الرجوع 10 ثواني
                onTap: _seekBackward,
                size: 35,
                imageSize: 30,
              ),
              const SizedBox(width: 22),
              _buildPlayPauseButton(size: 40, imageSize: 35),
              const SizedBox(width: 20),
              _buildSeekButton(
                imagePath: 'assets/image/444.png', // صورة التقدم 10 ثواني
                onTap: _seekForward,
                size: 35,
                imageSize: 30,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSeekButton({
    required String imagePath, // مسار الصورة في assets
    required VoidCallback onTap,
    double size = 35,
    double imageSize = 18,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: size,
        height: size,

        alignment: Alignment.center,
        child: Image.asset(imagePath, width: imageSize, height: imageSize),
      ),
    );
  }

  Widget _buildPlayPauseButton({double size = 50, double imageSize = 30}) {
    return GestureDetector(
      onTap: () {
        setState(() {
          if (_videoPlayerController.value.isPlaying) {
            _videoPlayerController.pause();
          } else {
            _videoPlayerController.play();
          }
        });
      },
      child: Container(
        width: size,
        height: size,

        alignment: Alignment.center,
        child: Image.asset(
          _videoPlayerController.value.isPlaying
              ? 'assets/image/555.png'
              : 'assets/image/333.png',
          width: imageSize,
          height: imageSize,
        ),
      ),
    );
  }

  Widget _buildBottomControls() {
    return AnimatedOpacity(
      opacity: _showControls ? 1.0 : 0.0,
      duration: const Duration(milliseconds: 300),
      child: Align(
        alignment: Alignment.bottomCenter,
        child: Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // شريط التقدم
              _buildProgressIndicator(),

              // الأزرار السفلية
              Row(
                textDirection:
                    TextDirection.ltr, // ← هذا يجعل ترتيب الأزرار ثابت

                children: [
                  _buildQualityDropdown(),

                  const SizedBox(width: 12),

                  // زر PiP
                  _buildCircleButton(
                    icon: Icons.picture_in_picture,
                    onTap: _enterPipMode,
                    tooltip: 'وضع الصورة في الصورة',
                    size: 35,
                    iconSize: 30,
                  ),

                  const Spacer(),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProgressIndicator() {
    return Container(
      margin: const EdgeInsets.only(bottom: 2),
      child: Row(
        textDirection: TextDirection.ltr, // ← هذا يجعل ترتيب الأزرار ثابت

        children: [
          Expanded(
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 8),
              child: VideoProgressIndicator(
                _videoPlayerController,
                allowScrubbing: true,
                colors: const VideoProgressColors(
                  playedColor: Colors.white,
                  bufferedColor: Colors.white54,
                  backgroundColor: Colors.white30,
                ),
              ),
            ),
          ),

          Text(
            _formatDuration(_videoPlayerController.value.position),
            style: const TextStyle(color: Colors.white, fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _buildPipContent() {
    if (_isLoading || !_videoPlayerController.value.isInitialized) {
      return const Center(
        child: CircularProgressIndicator(
          strokeWidth: 2,
          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
        ),
      );
    }

    return Container(
      color: Colors.black,
      child: Center(child: Chewie(controller: _chewieController)),
    );
  }
}
