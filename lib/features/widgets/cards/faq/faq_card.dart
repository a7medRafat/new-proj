import 'package:animated_text_kit/animated_text_kit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:jai/core/utils/colors.dart';
import 'package:jai/core/utils/dimensions.dart';
import 'package:jai/core/utils/utils.dart';
import 'package:jai/models/faq_model.dart';

class FaqCard extends StatefulWidget {
  const FaqCard({super.key, required this.faq, this.opened = false});
  final bool opened;
  final FaqModel faq;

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
                  Flexible(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SvgPicture.asset(
                          'help'.toSvg,
                          height: 20,
                          width: 20,
                          color: ColorsManager.surface,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            widget.faq.question ?? '',
                            softWrap: true,
                            style: Theme.of(context)
                                .textTheme
                                .bodyLarge
                                ?.copyWith(
                                    fontSize: Dimensions.FONT_SIZE_DEFAULT,
                                    fontWeight: FontWeight.w700),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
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
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Divider(
                    color: Theme.of(context)
                        .dividerTheme
                        .color
                        ?.withValues(alpha: 0.5),
                  ),
                  Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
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
                          TypewriterAnimatedText(widget.faq.answer ?? ''),
                        ],
                      ),
                    ),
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
