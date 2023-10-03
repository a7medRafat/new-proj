import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:jai/core/utils/dimensions.dart';
import 'package:jai/features/widgets/cards/faq/faq_card.dart';
import 'package:jai/features/widgets/icon_buttons/back_button.dart';

class FaqsScreen extends StatefulWidget {
  const FaqsScreen({super.key});

  @override
  State<FaqsScreen> createState() => _FaqsScreenState();
}

class _FaqsScreenState extends State<FaqsScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        title: Text(
          tr('faqs'),
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              fontSize: Dimensions.FONT_SIZE_EXTRA_HIGH_LARGE,
              fontWeight: FontWeight.w700),
        ),
        leading: const Back(),
        elevation: 0,
      ),
      body: ListView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
        children: const [
          FaqCard(opened: true),
          FaqCard(),
          FaqCard(),
          FaqCard(),
          FaqCard(),
        ],
      ),
    );
  }
}
