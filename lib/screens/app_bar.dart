import 'package:flutter/material.dart';

class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final bool showBackButton;
  final VoidCallback? onBackPressed;
  final bool showLogo;

  const CustomAppBar({
    super.key,
    required this.title,
    this.showBackButton = false,
    this.onBackPressed,
    this.showLogo = true,
  });

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight * 1);

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isPortrait =
        MediaQuery.of(context).orientation == Orientation.portrait;

    // تحديد ارتفاع الـ AppBar ديناميكياً
    final appBarHeight = isPortrait
        ? kToolbarHeight * 1.5
        : kToolbarHeight * 1.2;

    return AppBar(
      backgroundColor: const Color.fromRGBO(55, 71, 79, 1),
      automaticallyImplyLeading: false,
      toolbarHeight: appBarHeight,
      title: Container(
        height: appBarHeight,
        padding: const EdgeInsets.symmetric(vertical: 8.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // اللوجو على اليسار
            if (showLogo)
              Container(
                width: screenWidth * 0.15,
                height: screenWidth * 0.15,
                margin: const EdgeInsets.only(right: 8.0),
                child: Image.asset(
                  'assets/image/logoo.png',
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(8),
                      ),
                    );
                  },
                ),
              )
            else if (showBackButton)
              IconButton(
                icon: const Icon(Icons.arrow_back, color: Colors.white),
                onPressed: onBackPressed ?? () => Navigator.pop(context),
              )
            else
              const SizedBox(width: 48),

            // العنوان في المنتصف
            Expanded(
              child: Center(
                child: Text(
                  "3IN1 TV",
                  style: TextStyle(
                    fontFamily: 'RH-ZAK',
                    color: Colors.white,
                    fontSize: screenWidth * 0.06,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),

            // مساحة فارغة على اليمين لتوازن التصميم
            const SizedBox(width: 48),
          ],
        ),
      ),
    );
  }
}
