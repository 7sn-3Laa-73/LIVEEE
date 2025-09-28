import 'package:flutter/material.dart';
import 'package:liveee/screens/planspage.dart';

class FeatureDialog extends StatelessWidget {
  final String title;       // العنوان الأصغر (ميزة مميزة)
  final String featureName; // النص الأساسي (تسجيل الفيديو / تبديل القنوات)
  final String description; // الوصف اللي تحت

  const FeatureDialog({
    Key? key,
    required this.title,
    required this.featureName,
    required this.description,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: _buildFeatureDialog(context),
    );
  }

  Widget _buildFeatureDialog(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final screenWidth = constraints.maxWidth;
        final screenHeight = constraints.maxHeight;
        final referenceSize =
            screenWidth > screenHeight ? screenWidth : screenHeight;

        return Container(
          width: screenWidth,
          height: screenHeight,
          color: Colors.transparent,
          child: Center(
            child: Container(
              width: screenWidth,
              height: screenHeight,
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.8),
                borderRadius: BorderRadius.circular(referenceSize * 0.02),
              ),
              padding: EdgeInsets.symmetric(
                horizontal: screenWidth * 0.05,
                vertical: screenHeight * 0.05,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      title,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: referenceSize * 0.03,
                        fontFamily: 'RH-ZAK',
                        decoration: TextDecoration.none,
                      ),
                    ),
                  ),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      featureName,
                      style: TextStyle(
                        color: const Color.fromRGBO(212, 252, 0, 1),
                        fontSize: referenceSize * 0.05,
                        fontFamily: 'RH-ZAK',
                        decoration: TextDecoration.none,
                      ),
                    ),
                  ),
                  Text(
                    description,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: const Color.fromARGB(255, 133, 133, 133),
                      fontSize: referenceSize * 0.022,
                      fontFamily: 'RH-ZAK',
                      decoration: TextDecoration.none,
                    ),
                  ),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      "اذهب إلى الإعدادات < الخطط للترقية",
                      style: TextStyle(
                        color: const Color.fromARGB(255, 99, 99, 99),
                        fontSize: referenceSize * 0.018,
                        fontFamily: 'RH-ZAK',
                        decoration: TextDecoration.none,
                      ),
                    ),
                  ),
                  SizedBox(
                    width: referenceSize * 0.4,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => PlansPage()),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color.fromRGBO(212, 252, 0, 1),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(
                            referenceSize * 0.015,
                          ),
                        ),
                        padding: EdgeInsets.symmetric(
                          vertical: referenceSize * 0.015,
                        ),
                      ),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          "الترقية الي المميزة",
                          style: TextStyle(
                            color: Colors.black,
                            fontSize: referenceSize * 0.020,
                            fontWeight: FontWeight.bold,
                            fontFamily: 'RH-ZAK',
                            decoration: TextDecoration.none,
                          ),
                        ),
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      Navigator.pop(context);
                    },
                    child: Text(
                      "ربما لاحقا",
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: referenceSize * 0.018,
                        fontFamily: 'RH-ZAK',
                        decoration: TextDecoration.none,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
