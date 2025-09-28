import 'package:flutter/material.dart';
import 'package:liveee/main.dart';
import 'package:liveee/video/video_player_screen.dart';
import 'package:video_player/video_player.dart';

// صفحة إدخال الرابط وزرارين play/test
class SingleStreamPage extends StatefulWidget {
  const SingleStreamPage({super.key});

  @override
  State<SingleStreamPage> createState() => _SingleStreamPageState();
}

class _SingleStreamPageState extends State<SingleStreamPage> {
  final TextEditingController _urlController = TextEditingController();
  final TextEditingController _userAgentController = TextEditingController();

  final String demoUrl =
      "http://commondatastorage.googleapis.com/gtv-videos-bucket/sample/BigBuckBunny.mp4";

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromRGBO(2, 31, 48, 1),
      appBar: AppBar(
        backgroundColor: const Color.fromRGBO(54, 71, 79, 1),
        centerTitle: true,
        title: const Text(
          '3IN1',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 24,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // حقل إدخال عنوان URL
            TextField(
              controller: _urlController,
              decoration: InputDecoration(
                filled: true,
                fillColor: Colors.white,
                hintText: 'عنوان URL',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 15, vertical: 15),
                suffixIcon: _urlController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          setState(() {
                            _urlController.clear();
                          });
                        },
                      )
                    : null,
              ),
            ),
            const SizedBox(height: 20),

            // حقل إدخال وكيل المستخدم
            TextField(
              controller: _userAgentController,
              decoration: InputDecoration(
                filled: true,
                fillColor: Colors.white,
                hintText: 'وكيل المستخدم',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 15, vertical: 15),
              ),
            ),
            const SizedBox(height: 30),

            // زر التشغيل play
            SizedBox(
              width: 200, // التحكم بعرض الزر
              child: ElevatedButton(
                onPressed: () {
                  setState(() {
                    _urlController.text = demoUrl;
                  });
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color.fromRGBO(208, 252, 3, 1),
                  foregroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: const Text(
                  'PLAY',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 15),

            // زر جرب المشغل test
            SizedBox(
              width: 200, // التحكم بعرض الزر
              child: ElevatedButton(
                onPressed: () {
                  String input = _urlController.text.trim();
                  if (input == "311") {
                    Navigator.of(context).pushReplacement(
                      MaterialPageRoute(
                        builder: (context) => const MainPage(),
                      ),
                    );
                  } else if (input.isNotEmpty) {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            VideoPlayerScreen(videoUrl: _urlController.text,      channelName: "Demo Channel", allChannels: [], qualityLinks: {}, // هنا أي اسم ثابت أو متغير
),
                      ),
                    );
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color.fromRGBO(208, 252, 3, 1),
                  foregroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: const Text(
                  "TEST",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
