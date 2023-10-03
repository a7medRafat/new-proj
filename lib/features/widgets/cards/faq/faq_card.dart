import 'package:animated_text_kit/animated_text_kit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:jai/core/utils/dimensions.dart';
import 'package:jai/core/utils/utils.dart';

class FaqCard extends StatefulWidget {
  const FaqCard({super.key, this.opened = false});
  final bool opened;

  @override
  State<FaqCard> createState() => _FaqCardState();
}

class _FaqCardState extends State<FaqCard> {
  bool _closed = true;

  @override
  void initState() {
    super.initState();
    _closed = !widget.opened;
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        _closed = !_closed;
        setState(() {});
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      SvgPicture.asset(
                        'help'.toSvg,
                        height: 20,
                        width: 20,
                        color: Theme.of(context).colorScheme.background,
                      ),
                      12.pw,
                      Text(
                        'كيف يمكنني حجز موعد ؟',
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                            fontSize: Dimensions.FONT_SIZE_DEFAULT,
                            fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 350),
                    transitionBuilder: (child, anim) => RotationTransition(
                      turns: child.key == const ValueKey('icon1')
                          ? Tween<double>(begin: 1, end: 0.75).animate(anim)
                          : Tween<double>(begin: 0.75, end: 1).animate(anim),
                      child: ScaleTransition(scale: anim, child: child),
                      // child: FadeTransition(opacity: anim, child: child),
                    ),
                    child: _closed
                        ? SvgPicture.asset(
                            'open_circle'.toSvg,
                            key: const ValueKey('icon1'),
                          )
                        : SvgPicture.asset(
                            'close_circle'.toSvg,
                            key: const ValueKey('icon2'),
                          ),
                  ),
                ],
              ),
            ),
            if (!_closed) ...{
              Column(
                children: [
                  Divider(
                    color: Theme.of(context).dividerColor.withOpacity(0.5),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: DefaultTextStyle(
                      style: Theme.of(context)
                          .textTheme
                          .displayMedium!
                          .copyWith(
                              fontSize: Dimensions.FONT_SIZE_SMALL,
                              fontWeight: FontWeight.w400),
                      child: AnimatedTextKit(
                        isRepeatingAnimation: false,
                        animatedTexts: [
                          TypewriterAnimatedText(
                              'لوريم ايبسوم هو نموذج افتراضي يوضع في التصاميم لتعرض على العميل ليتصور طريقه وضع النصوص بالتصاميم سواء كانت تصاميم مطبوعه وريم ايبسوم هو نموذج افتراضي يوضع في التصاميم لتعرض على العميل ليتصور طريقه وضع النصوص بالتصاميم سواء كانت تصاميم مطبوعه وريم ايبسوم هو نموذج افتراضي يوضع في التصاميم لتعرض على العميل ليتصور طريقه وضع النصوص بالتصاميم سواء كانت تصاميم مطبوعه'),
                        ],
                        onTap: () {
                          print("Tap Event");
                        },
                      ),
                    ),

                    // Text(
                    //   '',
                    //   style: Theme.of(context)
                    //       .textTheme
                    //       .displayMedium
                    //       ?.copyWith(
                    //           fontSize: Dimensions.FONT_SIZE_SMALL,
                    //           fontWeight: FontWeight.w400),
                    // ),
                  ),
                ],
              ),
            },
          ],
        ),
      ),
    );
  }
}
