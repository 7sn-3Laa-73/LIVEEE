import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_phoenix/flutter_phoenix.dart';
import 'package:liveee/intro/main_home_page.dart';
import 'package:permission_handler/permission_handler.dart';
import 'screens/home_page.dart';
import 'screens/matches.dart';
import 'screens/settings_page.dart';
import 'screens/app_bar.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

DateTime? _lastAdShownTime;


void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await EasyLocalization.ensureInitialized();
  await MobileAds.instance.initialize();

  runApp(
    EasyLocalization(
      supportedLocales: [Locale('en'), Locale('ar'), Locale('es')],
      path: 'assets/translations',
      fallbackLocale: Locale('en'),
      child: Phoenix(child: MyApp()),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: '3IN 1 TV',
      theme: ThemeData(
        fontFamily: 'RH-ZAK',
        primaryColor: Color.fromRGBO(54, 71, 79, 1),
        scaffoldBackgroundColor: Color.fromRGBO(6, 41, 60, 1),
        textTheme: TextTheme(
          titleLarge: TextStyle(fontSize: 20.0, fontWeight: FontWeight.bold),
        ),
      ),
      localizationsDelegates: context.localizationDelegates,
      supportedLocales: context.supportedLocales,
      locale: context.locale,
      builder: (context, child) {
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(textScaleFactor: 1.0),
          child: child!,
        );
      },
      home: SplashScreen(),
    );
  }
}

// شاشة البداية (Splash Screen)
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  _SplashScreenState createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  double _opacity = 0.0;
  bool _permissionChecked = false;

  @override
  void initState() {
    super.initState();

    // بدء تأثير الظهور التدريجي
    Future.delayed(Duration(milliseconds: 300), () {
      setState(() {
        _opacity = 1.0;
      });
    });

    // طلب إذن التخزين بعد ظهور الصورة
    Future.delayed(Duration(milliseconds: 500), () {
      _requestStoragePermission();
    });
  }

  // دالة لطلب إذن التخزين
  Future<void> _requestStoragePermission() async {
    try {
      final status = await Permission.storage.status;

      if (status.isGranted) {
        // الانتقال بعد 3 ثوانٍ
        Future.delayed(Duration(seconds: 3), () {
          _navigateToMainPage();
        });
        return;
      }

      if (status.isDenied || status.isRestricted) {
        final result = await Permission.storage.request();

        if (result.isGranted) {
          // الانتقال بعد 3 ثوانٍ
          Future.delayed(Duration(seconds: 3), () {
            _navigateToMainPage();
          });
        } else if (result.isPermanentlyDenied) {
          _showPermissionDeniedDialog();
        } else {
          // الانتقال بعد 3 ثوانٍ
          Future.delayed(Duration(seconds: 3), () {
            _navigateToMainPage();
          });
        }
      }
    } catch (e) {
      // الانتقال بعد 3 ثوانٍ
      Future.delayed(Duration(seconds: 3), () {
        _navigateToMainPage();
      });
    } finally {
      setState(() {
        _permissionChecked = true;
      });
    }
  }

  void _navigateToMainPage() {
    if (mounted) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (context) => MainHomePage()),
      );
    }
  }

  void _showPermissionDeniedDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(
            'permission_required'.tr(),
            style: TextStyle(
              fontSize: 18 * MediaQuery.of(context).textScaleFactor,
            ),
          ),
          content: Text(
            'storage_permission_required_message'.tr(),
            style: TextStyle(
              fontSize: 16 * MediaQuery.of(context).textScaleFactor,
            ),
          ),
          actions: <Widget>[
            TextButton(
              child: Text(
                'continue_anyway'.tr(),
                style: TextStyle(
                  fontSize: 16 * MediaQuery.of(context).textScaleFactor,
                ),
              ),
              onPressed: () {
                Navigator.of(context).pop();
                _navigateToMainPage();
              },
            ),
            TextButton(
              child: Text(
                'settings'.tr(),
                style: TextStyle(
                  fontSize: 16 * MediaQuery.of(context).textScaleFactor,
                ),
              ),
              onPressed: () {
                Navigator.of(context).pop();
                openAppSettings();
              },
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    final isSmallScreen = screenSize.width < 350;

    return Scaffold(
      backgroundColor: Color.fromRGBO(2, 31, 48, 1),
      body: Stack(
        children: [
          Center(
            child: AnimatedOpacity(
              opacity: _opacity,
              duration: Duration(seconds: 2),
              child: Container(
                width: isSmallScreen
                    ? screenSize.width * 0.7
                    : screenSize.width * 0.5,
                height: isSmallScreen
                    ? screenSize.width * 0.7
                    : screenSize.width * 0.5,
                child: Image.asset(
                  'assets/image/logoo.png',
                  fit: BoxFit.contain,
                ),
              ),
            ),
          ),
          if (!_permissionChecked)
            Container(
              color: Colors.black.withOpacity(0.5),
              child: Center(
                child: CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// باقي الكود (MainPage و _MainPageState) يبقى كما هو
class MainPage extends StatefulWidget {
  const MainPage({super.key});

  @override
  _MainPageState createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  int _currentIndex = 0;
  InterstitialAd? _interstitialAd;
  bool _isInterstitialAdLoaded = false;

  final List<Widget> _pages = [
    CategoriesPage(),
    ChannelsssPage(),
    SettingsPage(),
  ];

  @override
  void initState() {
    super.initState();
    _loadInterstitialAd();
  }

  @override
  void dispose() {
    _interstitialAd?.dispose();
    super.dispose();
  }

  void _loadInterstitialAd() {
    InterstitialAd.load(
      adUnitId: 'ca-app-pub-7534402958097897/3279013145', // إعلان تجريبي
      request: AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (InterstitialAd ad) {
          _interstitialAd = ad;
          _isInterstitialAdLoaded = true;

          // إعداد معالج حدث عند إغلاق الإعلان
          _interstitialAd!
              .fullScreenContentCallback = FullScreenContentCallback(
            onAdDismissedFullScreenContent: (InterstitialAd ad) {
              ad.dispose();
              _isInterstitialAdLoaded = false;
              _loadInterstitialAd(); // تحميل إعلان جديد للاستخدام المستقبلي
            },
            onAdFailedToShowFullScreenContent:
                (InterstitialAd ad, AdError error) {
                  ad.dispose();
                  _isInterstitialAdLoaded = false;
                  _loadInterstitialAd(); // تحميل إعلان جديد للاستخدام المستقبلي
                },
          );
        },
        onAdFailedToLoad: (LoadAdError error) {
          _interstitialAd = null;
          _isInterstitialAdLoaded = false;
          // إعادة محاولة تحميل الإعلان بعد فترة
          Future.delayed(Duration(seconds: 30), () {
            if (mounted) {
              _loadInterstitialAd();
            }
          });
        },
      ),
    );
  }

  // دالة للتحقق إذا كان يمكن عرض الإعلان
  bool _canShowAd() {
    // إذا لم يتم عرض الإعلان من قبل، يمكن عرضه
    if (_lastAdShownTime == null) return true;

    // حساب الوقت المنقضي منذ آخر عرض للإعلان
    final elapsedTime = DateTime.now().difference(_lastAdShownTime!);

    // إذا مرت 5 دقائق أو أكثر منذ آخر عرض، يمكن عرض الإعلان مرة أخرى
    return elapsedTime.inMinutes >= 5;
  }

  void _showInterstitialAd() {
    if (_isInterstitialAdLoaded) {
      _interstitialAd!.show();
      _lastAdShownTime = DateTime.now();
    }
    // إذا لم يكن الإعلان جاهزاً، ننتقل مباشرة إلى الصفحة المطلوبة
    setState(() {
      _currentIndex = 1;
    });
  }

  // بناء شريط تنقل مخصص بدلاً من BottomNavigationBar
  Widget _buildCustomBottomNavBar() {
    final screenSize = MediaQuery.of(context).size;
    final isSmallScreen = screenSize.width < 600;

    // حساب ارتفاع شريط التنقل بشكل ديناميكي
    double navbarHeight = screenSize.height * 0.09;
    if (navbarHeight < 70) navbarHeight = 70;
    if (navbarHeight > 90) navbarHeight = 90;

    // حساب حجم الخط والأيقونات
    double iconSize = isSmallScreen
        ? screenSize.width * 0.08
        : screenSize.width * 0.03;
    double fontSize = isSmallScreen
        ? screenSize.width * 0.03
        : screenSize.width * 0.025;

    return Container(
      height: navbarHeight,
      decoration: BoxDecoration(
        color: Color.fromRGBO(54, 71, 79, 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            spreadRadius: 2,
            blurRadius: 5,
            offset: Offset(0, -2),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildNavItem(
            index: 0,
            icon: Icons.home,
            label: 'channels'.tr(),
            iconSize: iconSize,
            fontSize: fontSize,
          ),
          _buildNavItem(
            index: 1,
            icon: Icons.live_tv,
            label: 'matches'.tr(),
            iconSize: iconSize,
            fontSize: fontSize,
          ),
          _buildNavItem(
            index: 2,
            icon: Icons.settings,
            label: 'settings'.tr(),
            iconSize: iconSize,
            fontSize: fontSize,
          ),
        ],
      ),
    );
  }

  // بناء عنصر التنقل
  Widget _buildNavItem({
    required int index,
    required IconData icon,
    required String label,
    required double iconSize,
    required double fontSize,
  }) {
    final isSelected = _currentIndex == index;
    final color = isSelected ? Colors.white : Colors.white.withOpacity(0.7);

    return Expanded(
      child: GestureDetector(
        onTap: () {
          if (index == 1 && _canShowAd()) {
            _showInterstitialAd();
          } else {
            setState(() {
              _currentIndex = index;
            });
          }
        },
        child: Container(
          height: double.infinity,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: iconSize, color: color),
              SizedBox(height: 4),
              Text(
                label,
                style: TextStyle(
                  color: color,
                  fontSize: fontSize,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: _getAppBarTitle(_currentIndex),
        showBackButton: false,
      ),
      body: _pages[_currentIndex],
      bottomNavigationBar: _buildCustomBottomNavBar(),
    );
  }

  String _getAppBarTitle(int index) {
    switch (index) {
      case 0:
        return 'categories'.tr();
      case 1:
        return 'matches'.tr();
      case 2:
        return 'settings'.tr();
      default:
        return '3IN1 TV';
    }
  }
}