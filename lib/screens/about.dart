import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'dart:ui' as ui;

class AboutUsPage extends StatelessWidget {
  const AboutUsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    final isPortrait = MediaQuery.of(context).orientation == Orientation.portrait;
    
    // أحجام نصوص ديناميكية
    final titleFontSize = isPortrait ? screenWidth * 0.06 : screenHeight * 0.06;
    final headingFontSize = isPortrait ? screenWidth * 0.045 : screenHeight * 0.045;
    final bodyFontSize = isPortrait ? screenWidth * 0.035 : screenHeight * 0.035;
    final paddingSize = isPortrait ? screenWidth * 0.04 : screenHeight * 0.04;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Container(
        margin: EdgeInsets.only(top: MediaQuery.of(context).padding.top + 20),
        decoration: BoxDecoration(
          color: const Color.fromRGBO(0, 33, 50, 1),
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(20),
            topRight: Radius.circular(20),
          ),
        ),
        child: Column(
          children: [
            // شريط السحب
            Container(
              width: 40,
              height: 5,
              margin: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                color: Colors.grey[400],
                borderRadius: BorderRadius.circular(3),
              ),
            ),
            
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.all(paddingSize),
                child: Directionality(
                  textDirection: context.locale.languageCode == 'ar'
                      ? ui.TextDirection.rtl
                      : ui.TextDirection.ltr,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // عنوان الصفحة
                      Text(
                        tr('about_us'),
                        style: TextStyle(
                          fontFamily: 'RH-ZAK',
                          color: Colors.white,
                          fontSize: titleFontSize,
                          fontWeight: FontWeight.bold,
                          height: 1.5,
                        ),
                      ),
                      
                      SizedBox(height: paddingSize),
                      
                      // النص التمهيدي
                      Text(
                        tr('welcome_message'),
                        style: TextStyle(
                          fontFamily: 'RH-ZAK',
                          color: Colors.white,
                          fontSize: bodyFontSize,
                          height: 1.6,
                        ),
                        textAlign: TextAlign.justify,
                      ),
                      
                      SizedBox(height: paddingSize * 1.5),
                      
                      // عنوان الميزات
                      Text(
                        tr('app_features'),
                        style: TextStyle(
                          fontFamily: 'RH-ZAK',
                          color: Colors.white,
                          fontSize: headingFontSize,
                          fontWeight: FontWeight.bold,
                          height: 1.5,
                        ),
                      ),
                      
                      SizedBox(height: paddingSize),
                      
                      // المميزات
                      for (int i = 1; i <= 7; i++) ...[
                        _buildFeatureItem(
                          context,
                          tr('feature${i}_title'),
                          tr('feature${i}_desc'),
                          bodyFontSize,
                        ),
                        SizedBox(height: paddingSize * 0.8),
                      ],
                      
                      SizedBox(height: paddingSize * 1.5),
                      
                      // الخاتمة
                      Text(
                        tr('conclusion'),
                        style: TextStyle(
                          fontFamily: 'RH-ZAK',
                          color: Colors.white,
                          fontSize: bodyFontSize,
                          height: 1.6,
                          fontStyle: FontStyle.italic,
                        ),
                        textAlign: TextAlign.justify,
                      ),
                      
                      SizedBox(height: paddingSize * 2),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFeatureItem(BuildContext context, String title, String description, double bodyFontSize) {
    return Container(
      width: MediaQuery.of(context).size.width,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color.fromRGBO(0, 43, 60, 1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withOpacity(0.2), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontFamily: 'RH-ZAK',
              color: Colors.white,
              fontSize: bodyFontSize * 1.1,
              fontWeight: FontWeight.bold,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            description,
            style: TextStyle(
              fontFamily: 'RH-ZAK',
              color: Colors.white.withOpacity(0.9),
              fontSize: bodyFontSize,
              height: 1.5,
            ),
            textAlign: TextAlign.justify,
          ),
        ],
      ),
    );
  }
}
