import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'dart:ui' as ui;
import 'package:flutter/services.dart';

class PlansPage extends StatefulWidget {
  const PlansPage({super.key});

  @override
  State<PlansPage> createState() => _PlansPageState();
}

class _PlansPageState extends State<PlansPage> {

  @override
  void initState() {
    super.initState();
    // إجبار التطبيق على الوضع الطولي عند الدخول
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
  }

  @override
  void dispose() {
    // إعادة الوضع الطبيعي عند الخروج
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isArabic = context.locale.languageCode == 'ar';
    final direction = isArabic ? ui.TextDirection.rtl : ui.TextDirection.ltr;

    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: Color.fromRGBO(9, 37, 53, 1),
      appBar: AppBar(
        backgroundColor: Color.fromRGBO(49, 62, 68, 1),
        centerTitle: true,
        title: Text(
          'premium_title'.tr(),
          style: TextStyle(
            fontFamily: 'RH-ZAK',
            color: Colors.white,
            fontSize: screenWidth * 0.05,
            fontWeight: FontWeight.bold,
          ),
        ),
        elevation: 0,
      ),
      body: Directionality(
        textDirection: direction,
        child: Stack(
          children: [
            // المربع أعلى من المنتصف
            Positioned(
              top: screenHeight * 0.15,
              left: screenWidth * 0.05,
              right: screenWidth * 0.05,
              child: Container(
                decoration: BoxDecoration(
                  color: Color.fromRGBO(49, 62, 68, 1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: EdgeInsets.symmetric(
                        vertical: screenHeight * 0.02,
                        horizontal: screenWidth * 0.05,
                      ),
                      decoration: BoxDecoration(
                        color: Color.fromRGBO(24, 40, 61, 1),
                        borderRadius: BorderRadius.only(
                          bottomLeft: Radius.circular(20),
                          bottomRight: Radius.circular(20),
                        ),
                      ),
                      child: Text(
                        'premium_unlock'.tr(),
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: 'RH-ZAK',
                          color: Color.fromRGBO(189, 255, 37, 1),
                          fontSize: screenWidth * 0.045,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.all(screenWidth * 0.05),
                      child: Column(
                        children: [
                          _buildFeatureItem('feature_no_ads'.tr(), isArabic, screenWidth),
                          SizedBox(height: screenHeight * 0.015),
                          _buildFeatureItem('feature_screen_record'.tr(), isArabic, screenWidth),
                          SizedBox(height: screenHeight * 0.015),
                          _buildFeatureItem('feature_pip_mode'.tr(), isArabic, screenWidth),
                          SizedBox(height: screenHeight * 0.015),
                          _buildFeatureItem('feature_background_play'.tr(), isArabic, screenWidth),
                          SizedBox(height: screenHeight * 0.015),
                          _buildFeatureItem('feature_fast_switch'.tr(), isArabic, screenWidth),
                        ],
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: screenWidth * 0.05,
                        vertical: screenHeight * 0.02,
                      ),
                      child: SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () {},
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Color.fromRGBO(189, 255, 37, 1),
                            padding: EdgeInsets.symmetric(vertical: screenHeight * 0.02),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: Text(
                            'subscribe_now'.tr(),
                            style: TextStyle(
                              fontFamily: 'RH-ZAK',
                              color: Color.fromRGBO(9, 37, 53, 1),
                              fontSize: screenWidth * 0.045,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // الملاحظة أسفل الشاشة
            Positioned(
              bottom: screenHeight * 0.03,
              left: 0,
              right: 0,
              child: Column(
                children: [
                  Container(
                    padding: EdgeInsets.symmetric(
                      vertical: screenHeight * 0.005,
                      horizontal: screenWidth * 0.03,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      'note'.tr(),
                      style: TextStyle(
                        fontFamily: 'RH-ZAK',
                        color: Colors.red,
                        fontSize: screenWidth * 0.035,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  SizedBox(height: screenHeight * 0.015),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.03),
                    child: Text(
                      'note_text'.tr(),
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: 'RH-ZAK',
                        color: Colors.white,
                        fontSize: screenWidth * 0.033,
                        height: 1.4,
                      ),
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

  Widget _buildFeatureItem(String text, bool isArabic, double screenWidth) {
    return SizedBox(
      width: double.infinity,
      child: Text(
        text,
        textAlign: isArabic ? TextAlign.right : TextAlign.left,
        style: TextStyle(
          fontFamily: 'RH-ZAK',
          color: Colors.white,
          fontSize: screenWidth * 0.04,
          height: 1.5,
        ),
      ),
    );
  }
}
