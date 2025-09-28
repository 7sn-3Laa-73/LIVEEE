import 'package:flutter/material.dart';
import 'package:flutter_phoenix/flutter_phoenix.dart';
import 'PrivacyPolicyPage.dart';
import 'about.dart';
import 'planspage.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:restart_app/restart_app.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    final isPortrait =
        MediaQuery.of(context).orientation == Orientation.portrait;

    final boxWidth = isPortrait ? screenWidth * 0.9 : screenHeight * 0.9;
    final boxHeight = isPortrait ? screenHeight * 0.25 : screenWidth * 0.28;
    final iconSize = isPortrait ? screenWidth * 0.18 : screenHeight * 0.20;
    final fontSize = isPortrait ? screenWidth * 0.06 : screenHeight * 0.08;
    final spacing = isPortrait ? screenHeight * 0.025 : screenWidth * 0.025;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(spacing * .7),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          PageRouteBuilder(
                            pageBuilder:
                                (context, animation, secondaryAnimation) =>
                                    AboutUsPage(),
                            transitionsBuilder:
                                (
                                  context,
                                  animation,
                                  secondaryAnimation,
                                  child,
                                ) {
                                  var begin = Offset(0.0, 1.0);
                                  var end = Offset.zero;
                                  var curve = Curves.easeOut;
                                  var tween = Tween(
                                    begin: begin,
                                    end: end,
                                  ).chain(CurveTween(curve: curve));
                                  var offsetAnimation = animation.drive(tween);

                                  return SlideTransition(
                                    position: offsetAnimation,
                                    child: child,
                                  );
                                },
                            transitionDuration: Duration(milliseconds: 400),
                            opaque: false,
                            fullscreenDialog: true,
                          ),
                        );
                      },
                      child: _buildSettingBox(
                        'about_app'.tr(),
                        'assets/image/about.png',
                        fontSize,
                        boxWidth,
                        boxHeight,
                        iconSize,
                      ),
                    ),
                  ),
                  SizedBox(width: spacing),
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          PageRouteBuilder(
                            pageBuilder:
                                (context, animation, secondaryAnimation) =>
                                    PrivacyPolicyPage(),
                            transitionsBuilder:
                                (
                                  context,
                                  animation,
                                  secondaryAnimation,
                                  child,
                                ) {
                                  var begin = Offset(0.0, 1.0);
                                  var end = Offset.zero;
                                  var curve = Curves.easeOut;
                                  var tween = Tween(
                                    begin: begin,
                                    end: end,
                                  ).chain(CurveTween(curve: curve));
                                  var offsetAnimation = animation.drive(tween);

                                  return SlideTransition(
                                    position: offsetAnimation,
                                    child: child,
                                  );
                                },
                            transitionDuration: Duration(milliseconds: 400),
                            opaque: false,
                            fullscreenDialog: true,
                          ),
                        );
                      },
                      child: _buildSettingBox(
                        'privacy_policy'.tr(),
                        'assets/image/Privacy_Policy.png',
                        fontSize,
                        boxWidth,
                        boxHeight,
                        iconSize,
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: spacing),
              Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          PageRouteBuilder(
                            pageBuilder:
                                (context, animation, secondaryAnimation) =>
                                    PlansPage(),
                            transitionsBuilder:
                                (
                                  context,
                                  animation,
                                  secondaryAnimation,
                                  child,
                                ) {
                                  var begin = Offset(1.0, 0.0);
                                  var end = Offset.zero;
                                  var curve = Curves.easeOut;
                                  var tween = Tween(
                                    begin: begin,
                                    end: end,
                                  ).chain(CurveTween(curve: curve));
                                  var offsetAnimation = animation.drive(tween);

                                  return SlideTransition(
                                    position: offsetAnimation,
                                    child: child,
                                  );
                                },
                            transitionDuration: Duration(milliseconds: 400),
                          ),
                        );
                      },
                      child: _buildSettingBox(
                        'premium_version'.tr(),
                        'assets/image/Features.png',
                        fontSize,
                        boxWidth,
                        boxHeight,
                        iconSize,
                      ),
                    ),
                  ),
                  SizedBox(width: spacing),
                  Expanded(
                    child: _buildSettingBox(
                      'join_us'.tr(),
                      'assets/image/Join_us.png',
                      fontSize,
                      boxWidth,
                      boxHeight,
                      iconSize,
                    ),
                  ),
                ],
              ),
              SizedBox(height: spacing),
              Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          PageRouteBuilder(
                            pageBuilder:
                                (context, animation, secondaryAnimation) =>
                                    LanguageSelectionPage(),
                            transitionsBuilder:
                                (
                                  context,
                                  animation,
                                  secondaryAnimation,
                                  child,
                                ) {
                                  var begin = Offset(0.0, 1.0);
                                  var end = Offset.zero;
                                  var curve = Curves.easeOut;
                                  var tween = Tween(
                                    begin: begin,
                                    end: end,
                                  ).chain(CurveTween(curve: curve));
                                  var offsetAnimation = animation.drive(tween);

                                  return SlideTransition(
                                    position: offsetAnimation,
                                    child: child,
                                  );
                                },
                            transitionDuration: Duration(milliseconds: 400),
                            opaque: false,
                            fullscreenDialog: true,
                          ),
                        );
                      },
                      child: _buildSettingBox(
                        'language'.tr(),
                        'assets/image/language_icon.png',
                        fontSize,
                        boxWidth,
                        boxHeight,
                        iconSize,
                      ),
                    ),
                  ),
                  SizedBox(width: spacing),
                  Expanded(child: Container()),
                ],
              ),
              SizedBox(height: spacing),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSettingBox(
    String title,
    String imagePath,
    double fontSize,
    double boxWidth,
    double boxHeight,
    double iconSize,
  ) {
    return Container(
      width: boxWidth,
      height: boxHeight,
      decoration: BoxDecoration(
        color: Color.fromRGBO(5, 28, 41, 1),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.white, width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            spreadRadius: 1,
            blurRadius: 4,
            offset: Offset(0, 2),
          ),
        ],
      ),
      padding: EdgeInsets.all(12),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Image.asset(
            imagePath,
            width: iconSize,
            height: iconSize,
            errorBuilder: (context, error, stackTrace) {
              return Container(
                width: iconSize,
                height: iconSize,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Center(
                  child: Text(
                    "IMG",
                    style: TextStyle(
                      color: Color.fromRGBO(0, 33, 50, 1),
                      fontSize: 12,
                      fontFamily: 'RH-ZAK',
                    ),
                  ),
                ),
              );
            },
          ),
          SizedBox(height: 12),
          Flexible(
            child: Text(
              title,
              style: TextStyle(
                color: Colors.white,
                fontSize: fontSize,
                fontWeight: FontWeight.bold,
                fontFamily: 'RH-ZAK',
              ),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

class LanguageSelectionPage extends StatefulWidget {
  const LanguageSelectionPage({super.key});

  @override
  _LanguageSelectionPageState createState() => _LanguageSelectionPageState();
}

class _LanguageSelectionPageState extends State<LanguageSelectionPage> {
  // استخدام معرفات اللغات بدلاً من النصوص المترجمة للمقارنة
  String _selectedLanguageCode = 'ar'; // القيمة الافتراضية

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // ✅ هنا بقى مسموح تستخدم context
    final currentLocale = EasyLocalization.of(context)?.locale;
    if (currentLocale != null) {
      setState(() {
        _selectedLanguageCode = currentLocale.languageCode;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: Color.fromRGBO(11, 58, 85, 0.473),
      body: Container(
        margin: EdgeInsets.only(top: screenHeight * 0.5),
        decoration: BoxDecoration(
          color: Color.fromRGBO(9, 37, 53, 1),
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
              margin: EdgeInsets.symmetric(vertical: 16),
              decoration: BoxDecoration(
                color: Colors.grey[400],
                borderRadius: BorderRadius.circular(3),
              ),
            ),
            Text(
              'choose_language'.tr(),
              style: TextStyle(
                fontFamily: 'RH-ZAK',
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 20),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                children: [
                  _buildLanguageOption(
                    'arabic'.tr(),
                    'ar',
                    _selectedLanguageCode == 'ar',
                  ),
                  SizedBox(height: 15),
                  _buildLanguageOption(
                    'english'.tr(),
                    'en',
                    _selectedLanguageCode == 'en',
                  ),
                  SizedBox(height: 15),
                  _buildLanguageOption(
                    'espanol'.tr(), // استخدام الترجمة بدلاً من النص الثابت
                    'es',
                    _selectedLanguageCode == 'es',
                  ),
                  SizedBox(height: 30),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () async {
                        // تغيير اللغة حسب الاختيار باستخدام الكود
                        await context.setLocale(Locale(_selectedLanguageCode));

                        // إعادة تشغيل التطبيق لتحديث كل الصفحة باللغة الجديدة
                        Phoenix.rebirth(context);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Color.fromRGBO(208, 252, 3, 1),
                        padding: EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(
                        'apply'.tr(),
                        style: TextStyle(
                          fontFamily: 'RH-ZAK',
                          color: Color.fromRGBO(5, 28, 41, 1),
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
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

  Widget _buildLanguageOption(String languageName, String languageCode, bool isSelected) {
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedLanguageCode = languageCode;
        });
      },
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 18, horizontal: 20),
        decoration: BoxDecoration(
          color: Color.fromRGBO(5, 28, 42, 1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected
                ? Color.fromRGBO(208, 252, 3, 1)
                : Colors.transparent,
            width: 2,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              languageName,
              style: TextStyle(
                fontFamily: 'RH-ZAK',
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.normal,
              ),
            ),
            if (isSelected)
              Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: Color.fromRGBO(208, 252, 3, 1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.check,
                  color: Color.fromRGBO(5, 28, 41, 1),
                  size: 18,
                ),
              ),
          ],
        ),
      ),
    );
  }
}