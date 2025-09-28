import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:url_launcher/url_launcher.dart';
import 'dart:ui' as ui;

class PrivacyPolicyPage extends StatelessWidget {
  const PrivacyPolicyPage({super.key});

  // دالة لفتح البريد الإلكتروني
  _launchEmail() async {
    final Uri emailLaunchUri = Uri(
      scheme: 'mailto',
      path: 'footballthreeinone@example.com',
    );

    if (await canLaunch(emailLaunchUri.toString())) {
      await launch(emailLaunchUri.toString());
    } else {
      throw 'Could not launch email';
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    final isPortrait = MediaQuery.of(context).orientation == Orientation.portrait;

    final titleFontSize = isPortrait ? screenWidth * 0.06 : screenHeight * 0.06;
    final headingFontSize = isPortrait ? screenWidth * 0.045 : screenHeight * 0.045;
    final bodyFontSize = isPortrait ? screenWidth * 0.035 : screenHeight * 0.035;
    final paddingSize = isPortrait ? screenWidth * 0.04 : screenHeight * 0.04;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Container(
        margin: EdgeInsets.only(top: MediaQuery.of(context).padding.top + 20),
        decoration: BoxDecoration(
          color: Color.fromRGBO(0, 33, 50, 1),
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(20),
            topRight: Radius.circular(20),
          ),
        ),
        child: Column(
          children: [
            Container(
              width: 40,
              height: 5,
              margin: EdgeInsets.symmetric(vertical: 12),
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
                      Text(
                        'privacy_policy_title'.tr(),
                        style: TextStyle(
                          fontFamily: 'RH-ZAK',
                          color: Colors.white,
                          fontSize: titleFontSize,
                          fontWeight: FontWeight.bold,
                          height: 1.5,
                        ),
                      ),
                      SizedBox(height: paddingSize),
                      Text(
                        'privacy_intro'.tr(),
                        style: TextStyle(
                          fontFamily: 'RH-ZAK',
                          color: Colors.white,
                          fontSize: bodyFontSize,
                          height: 1.6,
                          fontWeight: FontWeight.normal,
                        ),
                        textAlign: TextAlign.justify,
                      ),
                      SizedBox(height: paddingSize * 1.5),
                      Text(
                        'information_we_collect'.tr(),
                        style: TextStyle(
                          fontFamily: 'RH-ZAK',
                          color: Colors.white,
                          fontSize: headingFontSize,
                          fontWeight: FontWeight.bold,
                          height: 1.5,
                        ),
                      ),
                      SizedBox(height: paddingSize),
                      _buildPrivacyItem(
                        context,
                        'personal_info'.tr(),
                        'personal_info_desc'.tr(),
                        bodyFontSize,
                      ),
                      SizedBox(height: paddingSize * 0.8),
                      _buildPrivacyItem(
                        context,
                        'usage_info'.tr(),
                        'usage_info_desc'.tr(),
                        bodyFontSize,
                      ),
                      SizedBox(height: paddingSize * 1.5),
                      Text(
                        'how_we_use_info'.tr(),
                        style: TextStyle(
                          fontFamily: 'RH-ZAK',
                          color: Colors.white,
                          fontSize: headingFontSize,
                          fontWeight: FontWeight.bold,
                          height: 1.5,
                        ),
                      ),
                      SizedBox(height: paddingSize),
                      _buildPrivacyItem(
                        context,
                        'service_use'.tr(),
                        'service_use_desc'.tr(),
                        bodyFontSize,
                      ),
                      SizedBox(height: paddingSize * 1.5),
                      Text(
                        'contact_us'.tr(),
                        style: TextStyle(
                          fontFamily: 'RH-ZAK',
                          color: Colors.white,
                          fontSize: headingFontSize,
                          fontWeight: FontWeight.bold,
                          height: 1.5,
                        ),
                      ),
                      SizedBox(height: paddingSize),
                      Text(
                        'contact_us_desc'.tr(),
                        style: TextStyle(
                          fontFamily: 'RH-ZAK',
                          color: Colors.white,
                          fontSize: bodyFontSize,
                          height: 1.6,
                          fontWeight: FontWeight.normal,
                        ),
                        textAlign: TextAlign.justify,
                      ),
                      SizedBox(height: paddingSize),
                      GestureDetector(
                        onTap: _launchEmail,
                        child: Text(
                          'email'.tr(),
                          style: TextStyle(
                            fontFamily: 'RH-ZAK',
                            color: Colors.blueAccent,
                            fontSize: bodyFontSize,
                            decoration: TextDecoration.underline,
                          ),
                        ),
                      ),
                      SizedBox(height: paddingSize * 2),
                      Text(
                        'conclusionn'.tr(),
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

  Widget _buildPrivacyItem(
      BuildContext context, String title, String description, double bodyFontSize) {
    return Container(
      width: MediaQuery.of(context).size.width,
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Color.fromRGBO(0, 43, 60, 1),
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
              fontSize: bodyFontSize * 1.05,
              fontWeight: FontWeight.bold,
              height: 1.4,
            ),
          ),
          if (description.isNotEmpty) SizedBox(height: 8),
          if (description.isNotEmpty)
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