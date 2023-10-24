import 'package:easy_localization/easy_localization.dart';
import 'package:flrx_validator/flrx_validator.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:jai/core/utils/dimensions.dart';
import 'package:jai/core/utils/utils.dart';
import 'package:jai/features/screens/map/your_destination_screen.dart';
import 'package:jai/features/screens/more/my_cars/my_cars_screen.dart';
import 'package:jai/features/screens/notifications/notifications_screen.dart';
import 'package:jai/features/screens/payment/payment_screen.dart';
import 'package:jai/features/widgets/buttons/custom_button.dart';
import 'package:jai/features/widgets/cards/base/empty_widget.dart';
import 'package:jai/features/widgets/cards/cart/cart_meal_card.dart';
import 'package:jai/features/widgets/cards/cart/cart_price_details_widget.dart';
import 'package:jai/features/widgets/cards/cart/receive_type_selector.dart';
import 'package:jai/features/widgets/form_widgets/input_form_field.dart';
import 'package:jai/features/widgets/icon_buttons/back_button.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key, this.fromNav = false});

  final bool fromNav;

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  bool _autoValidate = false;

  int _selectedTab = 0;
  bool _carSelected = false;
  String? _coupon;

  late List<CartMealCard> _meals;

  @override
  void initState() {
    super.initState();
    _meals = [
      CartMealCard(
        onDelete: (index) {
          _meals.removeWhere((notification) => notification.index == index);
          setState(() {});
        },
        index: 0,
      ),
      CartMealCard(
        onDelete: (index) {
          _meals.removeWhere((notification) => notification.index == index);
          setState(() {});
        },
        index: 1,
      ),
      CartMealCard(
        onDelete: (index) {
          _meals.removeWhere((notification) => notification.index == index);
          setState(() {});
        },
        index: 2,
      ),
    ];
  }

  _submitCoupon() {
    if (!_formKey.currentState!.validate()) {
      if (!_autoValidate) setState(() => _autoValidate = true);
      return;
    }

    _formKey.currentState?.save();
    FocusScope.of(context).unfocus();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        title: Text(
          tr('shopping_cart'),
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              fontSize: Dimensions.FONT_SIZE_EXTRA_HIGH_LARGE,
              fontWeight: FontWeight.w700),
        ),
        leading: widget.fromNav ? null : const Back(),
        elevation: 0,
        actions: [
          InkWell(
              onTap: () => Navigator.push(
                  context,
                  CupertinoPageRoute(
                      builder: (_) => const YourDestinationScreen())),
              child: SvgPicture.asset('route'.toSvg)),
          8.pw,
          InkWell(
              // onTap: () => Navigator.push(context,
              //     CupertinoPageRoute(builder: (_) => const MapScreen())),
              child: SvgPicture.asset('map'.toSvg)),
          8.pw,
          InkWell(
              onTap: () => Navigator.push(
                  context,
                  CupertinoPageRoute(
                      builder: (_) => const NotificationsScreen())),
              child: SvgPicture.asset('notifications'.toSvg)),
          8.pw,
        ],
      ),
      body: _meals.isEmpty
          ? EmptyWidget(
              title: tr('empty_cart'),
              assetPath: 'empty_cart'.toSvg,
            )
          : Form(
              key: _formKey,
              autovalidateMode: _autoValidate
                  ? AutovalidateMode.always
                  : AutovalidateMode.disabled,
              child: ListView(
                physics: const BouncingScrollPhysics(),
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                children: [
                  Text(
                    tr('orders'),
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        fontSize: Dimensions.FONT_SIZE_DEFAULT,
                        fontWeight: FontWeight.w700),
                  ),
                  6.ph,
                  SlidableAutoCloseBehavior(
                    child: Column(
                      children: _meals.map((meal) => meal).toList(),
                    ),
                  ),
                  24.ph,
                  Text(
                    tr('receive_way'),
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        fontSize: Dimensions.FONT_SIZE_DEFAULT,
                        fontWeight: FontWeight.w700),
                  ),
                  6.ph,
                  Row(
                    children: [
                      Expanded(
                        child: ReceiveTypeSelector(
                          onTap: () {
                            if (_selectedTab == 0) return;
                            _selectedTab = 0;
                            _carSelected = false;
                            setState(() {});
                          },
                          title: tr('from_store'),
                          assetPath: 'type_receiving'.toSvg,
                          selected: _selectedTab == 0,
                        ),
                      ),
                      10.pw,
                      Expanded(
                        child: ReceiveTypeSelector(
                          onTap: () async {
                            if (_selectedTab == 1) return;
                            _selectedTab = 1;
                            _carSelected = await Navigator.push(
                                    context,
                                    CupertinoPageRoute(
                                        builder: (_) => const MyCarsScreen(
                                            selector: true))) !=
                                null;
                            if (!_carSelected) _selectedTab = 0;
                            setState(() {});
                          },
                          title:
                              _carSelected ? '(نيسان أكس تريل)' : tr('to_car'),
                          assetPath: 'type_car'.toSvg,
                          selected: _selectedTab == 1,
                        ),
                      ),
                    ],
                  ),
                  24.ph,
                  InputFormField(
                    above: true,
                    labelText: tr('coupon'),
                    hintText: tr('enter_coupon_code'),
                    fillColor: Theme.of(context).cardColor,
                    prefixIcon: SvgPicture.asset('coupon'.toSvg),
                    suffixIcon: InkWell(
                      onTap: _submitCoupon,
                      child: Text(
                        tr('add'),
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            fontSize: Dimensions.FONT_SIZE_DEFAULT,
                            fontWeight: FontWeight.w400),
                      ),
                    ),
                    onSaved: (coupon) => _coupon = coupon,
                    validator: Validator(
                      rules: [
                        RequiredRule(
                            validationMessage: tr('coupon_validation')),
                      ],
                    ),
                  ),
                  24.ph,
                  const CartPriceDetailsWidget(),
                  24.ph,
                  CustomButton(
                    onTap: () => Navigator.push(
                        context,
                        CupertinoPageRoute(
                            builder: (_) => const PaymentScreen())),
                    title: tr('pay'),
                  ),
                  100.ph,
                ],
              ),
            ),
    );
  }
}
