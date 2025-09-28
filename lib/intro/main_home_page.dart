import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:liveee/intro/logiin.dart';
import 'package:liveee/main.dart';
import 'single_stream_page.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:permission_handler/permission_handler.dart';

class MainHomePage extends StatelessWidget {
  const MainHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: const Color.fromRGBO(2, 31, 48, 1),
      body: SafeArea(
        child: SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: screenHeight),
            child: IntrinsicHeight(
              child: Column(
                children: [
                  const Spacer(flex: 2),

                  // اللوجو
                  SizedBox(
                    width: screenWidth * 0.45,
                    height: screenWidth * 0.45,
                    child: Image.asset(
                      'assets/image/logoo.png',
                      fit: BoxFit.contain,
                    ),
                  ),

                  SizedBox(height: screenHeight * 0.04),

                  // الأزرار
                  Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: screenWidth * 0.06,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _buildButton(
                          context,
                          text: 'PLAY A SINGLE STREAM',
                          icon: Icons.play_arrow,
                          screenWidth: screenWidth,
                          onPressed: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (context) => const SingleStreamPage(),
                              ),
                            );
                          },
                        ),
                        SizedBox(height: screenHeight * 0.02),

                        _buildButton(
                          context,
                          text: 'DEVICE FROM DATA YOUR LOAD',
                          icon: Icons.photo,
                          screenWidth: screenWidth,
                          onPressed: () async {
                            var status = await Permission.photos.request();
                            if (status.isGranted) {
                              final picker = ImagePicker();
                              final XFile? image = await picker.pickImage(
                                source: ImageSource.gallery,
                              );
                              if (image != null) {
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (context) => Scaffold(
                                      appBar: AppBar(
                                        title: const Text("Selected Image"),
                                      ),
                                      body: Center(
                                        child: Image.file(File(image.path)),
                                      ),
                                    ),
                                  ),
                                );
                              }
                            } else {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text("Permission denied!"),
                                ),
                              );
                            }
                          },
                        ),
                        SizedBox(height: screenHeight * 0.02),

                        _buildButton(
                          context,
                          text: 'ADD YOUR PLAYLIST( via XC API )',
                          icon: Icons.login,
                          screenWidth: screenWidth,
                          onPressed: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (context) => const LoginPage(),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),

                  const Spacer(flex: 3),

                  // النص في الأسفل
                  Padding(
                    padding: EdgeInsets.all(screenWidth * 0.09),
                    child: Text(
                      'By using this application, you agree to the Terms of Services.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: screenWidth * 0.035,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildButton(
    BuildContext context, {
    required String text,
    required IconData icon,
    required VoidCallback onPressed,
    required double screenWidth,
  }) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.white,
        foregroundColor: const Color.fromRGBO(2, 31, 48, 1),
        padding: EdgeInsets.symmetric(
          horizontal: screenWidth * 0.05,
          vertical: screenWidth * 0.035,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(screenWidth * 0.025),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Icon(icon, size: screenWidth * 0.06),

          Flexible(
            child: Text(
              text,
              style: TextStyle(
                fontSize: screenWidth * 0.04,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
