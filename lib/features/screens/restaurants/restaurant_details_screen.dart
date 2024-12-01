import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:jai/core/utils/colors.dart';
import 'package:jai/core/utils/dimensions.dart';
import 'package:jai/core/utils/utils.dart';
import 'package:jai/core/widgets/app_progress_bar.dart';
import 'package:jai/core/widgets/favorite_button.dart';
import 'package:jai/cubit/branches/branch_cubit.dart';
import 'package:jai/cubit/branches/branches_states.dart' as branches_states;
import 'package:jai/cubit/branches/branches_states.dart';
import 'package:jai/cubit/cart/cart_cubit.dart';
import 'package:jai/cubit/cart/cart_states.dart' as cart_states;
import 'package:jai/features/screens/auth/login_screen.dart';
import 'package:jai/features/screens/nav/screens/cart_screen.dart';
import 'package:jai/features/screens/restaurants/details_tabs/menu_view.dart';
import 'package:jai/features/screens/restaurants/details_tabs/table_booking_view.dart';
import 'package:jai/features/widgets/cards/restaurants/restaurant_details/restaurant_details_card.dart';
import 'package:jai/features/widgets/cards/restaurants/restaurant_details/restaurant_images_carousel_sliders_widget.dart';
import 'package:jai/features/widgets/custom_tab_bar/custom_tab_bar.dart';
import 'package:jai/features/widgets/data_widgets/custom_snackbar.dart';

class RestaurantDetailsScreen extends StatefulWidget {
  const RestaurantDetailsScreen({super.key, required this.branchId});
  final int branchId;

  @override
  State<RestaurantDetailsScreen> createState() =>
      _RestaurantDetailsScreenState();
}

class _RestaurantDetailsScreenState extends State<RestaurantDetailsScreen> {
  int _selectedTab = 0;

  List<String> _tabs = [];
  bool _favorite = false;
  @override
  void initState() {
    super.initState();
    _getData();
  }

  _getData() {
    BranchCubit.get(context).getBranchDetails(widget.branchId);
    CartCubit.get(context).getCartCounts();
  }

  @override
  Widget build(BuildContext context) {
    CartCubit cartCubit = CartCubit.get(context);
    final BranchCubit branchCubit = BranchCubit.get(context);

    return DefaultTabController(
      length: _tabs.length,
      child: Scaffold(
        body: BlocConsumer<BranchCubit, branches_states.BranchesStates>(
          listener: (context, branchState) {
            if (branchState is branches_states.GetBranchDetailsErrorState) {
              showCustomSnackBar(branchState.message, context);
              if (branchState.statusCode == 401) {
                Navigator.pushAndRemoveUntil(
                    context,
                    CupertinoPageRoute(builder: (_) => const LoginScreen()),
                    (route) => false);
              }
            } else if (branchState
                is branches_states.GetBranchDetailsSuccessState) {
              _favorite = branchState.branch.favorite ?? false;

              _tabs = [
                tr('menu'),
                if (branchState.branch.tableBooking ?? false)
                  tr('table_booking'),
              ];
            } else if (branchState is branches_states.AddFavBranchErrorState) {
              showCustomSnackBar(branchState.message, context);

              setState(() {});
              if (branchState.statusCode == 401) {
                Navigator.pushAndRemoveUntil(
                    context,
                    CupertinoPageRoute(builder: (_) => const LoginScreen()),
                    (route) => false);
              }
            }
          },
          buildWhen: (previous, current) {
            return current is GetBranchDetailsSuccessState ||
                current is GetBranchDetailsLoadingState;
          },
          builder: (context, branchState) {
            if (branchState is branches_states.GetBranchDetailsLoadingState) {
              return const AppProgressBar();
            } else if (branchState is GetBranchDetailsSuccessState) {
              return Stack(
                alignment: Alignment.bottomCenter,
                children: [
                  CustomScrollView(
                    physics: const BouncingScrollPhysics(),
                    slivers: <Widget>[
                      SliverAppBar(
                        pinned: true,
                        snap: false,
                        floating: false,
                        backgroundColor: Theme.of(context).cardColor,
                        expandedHeight: 275.h,
                        leading: Container(
                          margin: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: Theme.of(context).cardColor,
                            shape: BoxShape.circle,
                          ),
                          child: IconButton(
                            onPressed: () => Navigator.pop(context),
                            icon: SvgPicture.asset(
                              'arrow_back'.toSvg,
                              matchTextDirection: true,
                              height: 24,
                              width: 24,
                            ),
                          ),
                        ),
                        flexibleSpace: Stack(
                          children: [
                            FlexibleSpaceBar(
                              background: RestaurantImagesCarouselSlidersWidget(
                                  data: branchState.branch.coverImages ?? []),
                            ),
                            PositionedDirectional(
                              end: 16,
                              top: 35,
                              // bottom: 16,
                              child: Container(
                                width: 36,
                                height: 36,
                                margin: const EdgeInsets.all(4),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  shape: BoxShape.circle,
                                ),
                                child: FavoriteButton(
                                  key: ValueKey(branchState.branch.id),
                                  isFavorite: _favorite,
                                  onPressed: () {
                                    branchCubit.addFavBranch(
                                        branchState.branch.id!,
                                        branchState.branch.favorite ?? false);
                                    setState(() {
                                      _favorite = !_favorite;
                                    });
                                  },
                                  unSelectedColor: ColorsManager.primaryColor,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      SliverToBoxAdapter(
                        child: Column(
                          children: [
                            Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 16),
                              child: Column(
                                children: [
                                  16.ph,
                                  BlocProvider<BranchCubit>.value(
                                    value: branchCubit,
                                    child: RestaurantDetailsCard(
                                        branch: branchState.branch),
                                  ),
                                  16.ph,
                                  if (_tabs.length > 1)
                                    CustomTabBar(
                                        onTap: (value) {
                                          _selectedTab = value;
                                          setState(() {});
                                        },
                                        tabs: _tabs),
                                ],
                              ),
                            ),
                            _selectedTab == 0
                                ? MenuView(
                                    branchId: widget.branchId,
                                  )
                                : BlocProvider<BranchCubit>.value(
                                    value: branchCubit,
                                    child: TableBookingView(
                                      branch: branchState.branch,
                                    ),
                                  ),
                            80.ph,
                          ],
                        ),
                      ),
                    ],
                  ),
                  if (_selectedTab == 0)
                    BlocConsumer<CartCubit, cart_states.CartStates>(
                      listener: (context, cartState) {
                        if (cartState is cart_states.GetCartCountsErrorState) {
                          showCustomSnackBar(cartState.message, context);
                          if (cartState.statusCode == 401) {
                            Navigator.pushAndRemoveUntil(
                                context,
                                CupertinoPageRoute(
                                    builder: (_) => const LoginScreen()),
                                (route) => false);
                          }
                        }
                      },
                      builder: (context, cartState) {
                        if (cartState
                            is cart_states.GetCartCountsLoadingState) {
                          return const AppProgressBar();
                        }
                        return InkWell(
                          onTap: cartCubit.cartCounts?.amount != 0
                              ? () => Navigator.push(
                                  context,
                                  CupertinoPageRoute(
                                      builder: (_) => const CartScreen()))
                              : null,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 16),
                            color: Colors.white,
                            child: Stack(
                              children: [
                                Container(
                                  margin: EdgeInsetsDirectional.fromSTEB(
                                      32, 0, 0, 0),
                                  height: 50,
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 8),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadiusDirectional.only(
                                        topEnd: Radius.circular(50),
                                        bottomEnd: Radius.circular(50),
                                        topStart: Radius.circular(10),
                                        bottomStart: Radius.circular(10)),
                                    color: Theme.of(context)
                                        .primaryColor
                                        .withOpacity(1),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Theme.of(context)
                                            .shadowColor
                                            .withOpacity(0.02),
                                        offset: const Offset(0, 0),
                                        blurRadius: 5,
                                      ),
                                    ],
                                  ),
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Row(
                                        children: [
                                          40.pw,
                                          Text(
                                            tr('cart_orders'),
                                            style: Theme.of(context)
                                                .textTheme
                                                .displaySmall
                                                ?.copyWith(
                                                    fontSize: Dimensions
                                                        .FONT_SIZE_DEFAULT,
                                                    fontWeight:
                                                        FontWeight.w700),
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ],
                                      ),
                                      Row(
                                        children: [
                                          Text(
                                            '${cartCubit.cartCounts?.amount} ${tr('rs')}',
                                            style: Theme.of(context)
                                                .textTheme
                                                .displaySmall
                                                ?.copyWith(
                                                    fontSize: Dimensions
                                                        .FONT_SIZE_DEFAULT,
                                                    fontWeight:
                                                        FontWeight.w700),
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                          const SizedBox(width: 12),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                                Container(
                                  height: 50,
                                  width: 50,
                                  decoration: BoxDecoration(
                                    color: (cartCubit.cartCounts?.amount != 0
                                            ? Theme.of(context)
                                                .colorScheme
                                                .secondary
                                            : ColorsManager.grayColor)
                                        .withOpacity(1),
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: Theme.of(context)
                                          .scaffoldBackgroundColor,
                                      width: 6,
                                    ),
                                  ),
                                  alignment: Alignment.center,
                                  child: Text(
                                    cartCubit.cartCounts?.itemsCount
                                            ?.toString() ??
                                        '0',
                                    style: Theme.of(context)
                                        .textTheme
                                        .displaySmall
                                        ?.copyWith(
                                            fontSize:
                                                Dimensions.FONT_SIZE_DEFAULT,
                                            fontWeight: FontWeight.w700),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                ],
              );
            } else if (branchState is GetBranchDetailsErrorState) {
              return Center(
                  child: Text(
                branchState.message,
                softWrap: true,
                style: Theme.of(context).textTheme.displayMedium!.copyWith(
                      fontSize: Dimensions.FONT_SIZE_LARGE,
                      fontWeight: FontWeight.w600,
                    ),
              ));
            } else {
              return const SizedBox.shrink();
            }
          },
        ),
      ),
    );
  }
}
