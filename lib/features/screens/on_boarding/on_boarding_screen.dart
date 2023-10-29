import 'package:carousel_slider/carousel_slider.dart';
import 'package:dots_indicator/dots_indicator.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:jai/core/utils/dimensions.dart';
import 'package:jai/core/utils/utils.dart';
import 'package:jai/features/screens/auth/login_screen.dart';
import 'package:jai/features/widgets/custom_packages/double_back_to_close/custom_double_back_to_close.dart';
import 'package:jai/models/on_boarding_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

class OnBoardingScreen extends StatefulWidget {
  const OnBoardingScreen({Key? key}) : super(key: key);

  @override
  State<OnBoardingScreen> createState() => _OnBoardingScreenState();
}

class _OnBoardingScreenState extends State<OnBoardingScreen> {
  CarouselController buttonCarouselController = CarouselController();
  int indicatorIndex = 0;

  final List<OnBoardingModel> models = [
    OnBoardingModel(
        title: 'لوريم إيبسوم',
        description:
            'طريقة لكتابة النصوص في النشر والتصميم الجرافيكي تستخدم بشكل شائع لتوضيح'),
    OnBoardingModel(
        title: 'لوريم إيبسوم',
        description:
            'طريقة لكتابة النصوص في النشر والتصميم الجرافيكي تستخدم بشكل شائع لتوضيح'),
    OnBoardingModel(
        title: 'لوريم إيبسوم',
        description:
            'طريقة لكتابة النصوص في النشر والتصميم الجرافيكي تستخدم بشكل شائع لتوضيح'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.secondary,
      body: CustomDoubleBackToClose(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            SafeArea(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  TextButton(
                    onPressed: () async {
                      final SharedPreferences sharedPreferences =
                          await SharedPreferences.getInstance();
                      sharedPreferences.setBool('on_boarding_viewed', true);

                      if (!mounted) return;

                      Navigator.pushAndRemoveUntil(
                          context,
                          CupertinoPageRoute(
                              builder: (context) => const LoginScreen()),
                          (route) => false);
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 5),
                      child: Text(
                        tr('skip'),
                        style: Theme.of(context)
                            .textTheme
                            .displaySmall
                            ?.copyWith(
                                fontSize: Dimensions.FONT_SIZE_LARGE,
                                fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Stack(
              alignment: Alignment.topCenter,
              children: [
                Image.asset(
                  'background_circles'.toImage,
                  height: 450.h,
                  width: double.infinity,
                  color: Theme.of(context).cardColor,
                  fit: BoxFit.cover,
                ),
                Column(
                  children: [
                    CarouselSlider.builder(
                      carouselController: buttonCarouselController,
                      options: CarouselOptions(
                        aspectRatio: 16 / 9,
                        viewportFraction: 1,
                        enableInfiniteScroll: false,
                        scrollDirection: Axis.horizontal,
                        scrollPhysics: const NeverScrollableScrollPhysics(),
                        // autoPlay: true,
                        // autoPlayInterval: const Duration(seconds: 3),
                        // autoPlayAnimationDuration: const Duration(milliseconds: 800),
                        onPageChanged: (index, reason) {
                          setState(() {
                            indicatorIndex = index;
                          });
                        },
                      ),
                      itemCount: models.length,
                      itemBuilder: (BuildContext context, int index, int i) {
                        return Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Text(
                              models[index].title,
                              style: Theme.of(context)
                                  .textTheme
                                  .displaySmall
                                  ?.copyWith(
                                      fontSize: Dimensions.APP_NAME,
                                      fontWeight: FontWeight.w700),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              models[index].description,
                              style: Theme.of(context)
                                  .textTheme
                                  .displaySmall
                                  ?.copyWith(
                                      fontSize:
                                          Dimensions.FONT_SIZE_EXTRA_LARGE,
                                      fontWeight: FontWeight.w400),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        );
                      },
                    ),
                    DotsIndicator(
                      dotsCount: models.length,
                      position: indicatorIndex,
                      decorator: DotsDecorator(
                        activeSize: const Size(12, 12),
                        size: const Size(12, 12),
                        shape: RoundedRectangleBorder(
                            side:
                                BorderSide(color: Theme.of(context).cardColor),
                            borderRadius: BorderRadius.circular(900)),
                        activeShape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(900)),
                        spacing: const EdgeInsets.symmetric(horizontal: 4),
                        color: Colors.transparent,
                        activeColor: Theme.of(context).cardColor,
                      ),
                    ),
                    32.ph,
                    InkWell(
                      onTap: () async {
                        if (indicatorIndex == 2) {
                          final SharedPreferences sharedPreferences =
                              await SharedPreferences.getInstance();
                          sharedPreferences.setBool('on_boarding_viewed', true);

                          if (!mounted) return;

                          Navigator.pushAndRemoveUntil(
                              context,
                              CupertinoPageRoute(
                                builder: (context) => const LoginScreen(),
                              ),
                              (route) => false);
                        } else {
                          buttonCarouselController.nextPage();
                        }
                      },
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Theme.of(context).cardColor,
                            ),
                            alignment: Alignment.center,
                            child: Icon(
                              Icons.arrow_forward,
                              color: Theme.of(context).colorScheme.secondary,
                            ),
                          ),
                          SizedBox(
                            width: 60,
                            height: 60,
                            child: TweenAnimationBuilder<double>(
                              tween: Tween<double>(
                                  begin: 0.0,
                                  end: (models.length -
                                          (models.length -
                                              indicatorIndex -
                                              1)) /
                                      models.length),
                              duration: const Duration(milliseconds: 800),
                              builder: (context, value, _) =>
                                  CircularProgressIndicator(
                                color: Theme.of(context).cardColor,
                                value: value,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
